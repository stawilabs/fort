//nolint:revive // "mail" is the domain term for this package; renaming it to avoid the stdlib name would reduce clarity.
package mail

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"mime"
	"mime/multipart"
	netmail "net/mail"
	"path/filepath"
	"strings"

	"github.com/pitabwire/util"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/models"
	"github.com/antinvestor/stawi-email/apps/control-plane/service/repository"
)

const (
	messageStatusStored = "STORED"
	messageStatusFailed = "FAILED"
	messageStatusSent   = "SENT"
)

var (
	errFileStoreRequired      = errors.New("files service is required for message storage")
	errSMTPRelayNotConfigured = errors.New("smtp relay not configured")
)

type FileStore interface {
	Upload(context.Context, FileUpload) (*StoredFile, error)
}

type StoredFile struct {
	MediaID    string
	ServerName string
	ContentURI string
}

type FileUpload struct {
	FileName       string
	ContentType    string
	Content        []byte
	OrganizationID string
	Labels         map[string]string
	IdempotencyKey string
}

type Relay interface {
	Send(ctx context.Context, from string, recipients []string, raw []byte) error
}

type Manager struct {
	messageRepo    repository.MailMessageRepository
	attachmentRepo repository.MessageAttachmentRepository
	fileStore      FileStore
	relay          Relay
}

func NewManager(
	messageRepo repository.MailMessageRepository,
	attachmentRepo repository.MessageAttachmentRepository,
	fileStore FileStore,
	relay Relay,
) *Manager {
	return &Manager{
		messageRepo:    messageRepo,
		attachmentRepo: attachmentRepo,
		fileStore:      fileStore,
		relay:          relay,
	}
}

func (m *Manager) StoreInbound(
	ctx context.Context,
	tenantID, envelopeFrom string,
	envelopeRecipients []string,
	raw []byte,
) (*models.MailMessage, []*models.MessageAttachment, error) {
	return m.store(ctx, "INBOUND", tenantID, envelopeFrom, envelopeRecipients, raw, false)
}

func (m *Manager) SubmitOutbound(
	ctx context.Context,
	tenantID, envelopeFrom string,
	envelopeRecipients []string,
	raw []byte,
	sendNow bool,
) (*models.MailMessage, []*models.MessageAttachment, error) {
	return m.store(ctx, "OUTBOUND", tenantID, envelopeFrom, envelopeRecipients, raw, sendNow)
}

func (m *Manager) GetMessage(
	ctx context.Context,
	messageID string,
) (*models.MailMessage, []*models.MessageAttachment, error) {
	msg, err := m.messageRepo.GetByID(ctx, messageID)
	if err != nil {
		return nil, nil, err
	}
	atts, err := m.attachmentRepo.ListByMessageID(ctx, messageID)
	if err != nil {
		return nil, nil, err
	}
	return msg, atts, nil
}

func (m *Manager) store(
	ctx context.Context,
	direction, tenantID, envelopeFrom string,
	envelopeRecipients []string,
	raw []byte,
	sendNow bool,
) (*models.MailMessage, []*models.MessageAttachment, error) {
	if m.fileStore == nil {
		return nil, nil, errFileStoreRequired
	}

	parsed, err := parseMessage(raw)
	if err != nil {
		return nil, nil, err
	}
	if envelopeFrom == "" {
		envelopeFrom = parsed.HeaderFrom
	}
	if len(envelopeRecipients) == 0 {
		envelopeRecipients = parsed.HeaderTo
	}
	contentHash := hashContent(direction, tenantID, envelopeFrom, envelopeRecipients, raw)

	existing, err := m.messageRepo.GetByContentHash(ctx, tenantID, direction, contentHash)
	if err == nil && existing != nil && existing.GetID() != "" {
		atts, listErr := m.attachmentRepo.ListByMessageID(ctx, existing.GetID())
		return existing, atts, listErr
	}

	rawFile, err := m.uploadRawMessage(ctx, direction, tenantID, contentHash, parsed.MessageID, raw)
	if err != nil {
		return nil, nil, err
	}

	msg, err := m.buildMessageModel(direction, tenantID, envelopeFrom, envelopeRecipients, contentHash, parsed, rawFile)
	if err != nil {
		return nil, nil, err
	}

	createErr := m.messageRepo.Create(ctx, msg)
	if createErr != nil {
		return nil, nil, fmt.Errorf("create message: %w", createErr)
	}

	attachments, err := m.storeAttachments(ctx, tenantID, direction, contentHash, msg.GetID(), parsed.Attachments)
	if err != nil {
		m.markMessageFailed(ctx, msg, err.Error())
		return nil, nil, err
	}

	if direction == "OUTBOUND" && sendNow {
		sendErr := m.sendOutbound(ctx, msg, envelopeFrom, envelopeRecipients, raw)
		if sendErr != nil {
			return msg, attachments, sendErr
		}
	}

	util.Log(ctx).Info("message stored",
		"message_id", msg.GetID(),
		"direction", direction,
		"attachments", len(attachments),
	)

	return msg, attachments, nil
}

func (m *Manager) uploadRawMessage(
	ctx context.Context,
	direction, tenantID, contentHash, messageID string,
	raw []byte,
) (*StoredFile, error) {
	rawFile, err := m.fileStore.Upload(ctx, FileUpload{
		FileName:       safeMessageFileName(messageID),
		ContentType:    "message/rfc822",
		Content:        raw,
		OrganizationID: tenantPrincipal(tenantID),
		Labels: map[string]string{
			"direction": direction,
			"kind":      "raw-message",
		},
		IdempotencyKey: contentHash + ":raw",
	})
	if err != nil {
		return nil, fmt.Errorf("upload raw message: %w", err)
	}
	return rawFile, nil
}

func (m *Manager) buildMessageModel(
	direction, tenantID, envelopeFrom string,
	envelopeRecipients []string,
	contentHash string,
	parsed *parsedMessage,
	rawFile *StoredFile,
) (*models.MailMessage, error) {
	envRecipientsJSON, err := json.Marshal(envelopeRecipients)
	if err != nil {
		return nil, fmt.Errorf("marshal envelope recipients: %w", err)
	}
	headerToJSON, err := json.Marshal(parsed.HeaderTo)
	if err != nil {
		return nil, fmt.Errorf("marshal header recipients: %w", err)
	}

	msg := &models.MailMessage{
		Direction:          direction,
		MessageID:          parsed.MessageID,
		ContentHash:        contentHash,
		EnvelopeFrom:       envelopeFrom,
		EnvelopeRecipients: string(envRecipientsJSON),
		HeaderFrom:         parsed.HeaderFrom,
		HeaderTo:           string(headerToJSON),
		Subject:            parsed.Subject,
		RawMediaID:         rawFile.MediaID,
		RawContentURI:      rawFile.ContentURI,
		Status:             messageStatusStored,
	}
	msg.TenantID = tenantID
	return msg, nil
}

func (m *Manager) storeAttachments(
	ctx context.Context,
	tenantID, direction, contentHash, messageID string,
	parsedAttachments []parsedAttachment,
) ([]*models.MessageAttachment, error) {
	attachments := make([]*models.MessageAttachment, 0, len(parsedAttachments))
	for idx, att := range parsedAttachments {
		file, uploadErr := m.fileStore.Upload(ctx, FileUpload{
			FileName:       att.FileName,
			ContentType:    att.ContentType,
			Content:        att.Content,
			OrganizationID: tenantPrincipal(tenantID),
			Labels: map[string]string{
				"direction": direction,
				"kind":      "attachment",
			},
			IdempotencyKey: fmt.Sprintf("%s:attachment:%d", contentHash, idx),
		})
		if uploadErr != nil {
			return nil, fmt.Errorf("upload attachment %s: %w", att.FileName, uploadErr)
		}

		model := &models.MessageAttachment{
			MessageID:   messageID,
			FileName:    att.FileName,
			ContentType: att.ContentType,
			ContentID:   att.ContentID,
			Disposition: att.Disposition,
			Inline:      att.Inline,
			SizeBytes:   int64(len(att.Content)),
			MediaID:     file.MediaID,
			ContentURI:  file.ContentURI,
		}
		model.TenantID = tenantID
		createErr := m.attachmentRepo.Create(ctx, model)
		if createErr != nil {
			return nil, fmt.Errorf("create message attachment: %w", createErr)
		}
		attachments = append(attachments, model)
	}

	return attachments, nil
}

func (m *Manager) sendOutbound(
	ctx context.Context,
	msg *models.MailMessage,
	envelopeFrom string,
	envelopeRecipients []string,
	raw []byte,
) error {
	if m.relay == nil {
		m.markMessageFailed(ctx, msg, errSMTPRelayNotConfigured.Error())
		return errSMTPRelayNotConfigured
	}

	sendErr := m.relay.Send(ctx, envelopeFrom, envelopeRecipients, raw)
	if sendErr != nil {
		m.markMessageFailed(ctx, msg, sendErr.Error())
		return fmt.Errorf("relay message: %w", sendErr)
	}

	msg.Status = messageStatusSent
	_, updateErr := m.messageRepo.Update(ctx, msg)
	if updateErr != nil {
		return fmt.Errorf("update sent message: %w", updateErr)
	}

	return nil
}

func (m *Manager) markMessageFailed(ctx context.Context, msg *models.MailMessage, lastError string) {
	msg.Status = messageStatusFailed
	msg.LastError = lastError
	_, _ = m.messageRepo.Update(ctx, msg)
}

type parsedMessage struct {
	MessageID   string
	Subject     string
	HeaderFrom  string
	HeaderTo    []string
	Attachments []parsedAttachment
}

type parsedAttachment struct {
	FileName    string
	ContentType string
	ContentID   string
	Disposition string
	Inline      bool
	Content     []byte
}

func parseMessage(raw []byte) (*parsedMessage, error) {
	msg, err := netmail.ReadMessage(bytes.NewReader(raw))
	if err != nil {
		return nil, fmt.Errorf("parse RFC822 message: %w", err)
	}

	pm := &parsedMessage{
		MessageID: strings.TrimSpace(msg.Header.Get("Message-Id")),
		Subject:   msg.Header.Get("Subject"),
		HeaderTo:  parseAddressList(msg.Header.Get("To")),
	}
	if from := parseAddressList(msg.Header.Get("From")); len(from) > 0 {
		pm.HeaderFrom = from[0]
	}

	contentType := msg.Header.Get("Content-Type")
	mediaType, params, parseErr := mime.ParseMediaType(contentType)
	if parseErr == nil && strings.HasPrefix(strings.ToLower(mediaType), "multipart/") {
		mr := multipart.NewReader(msg.Body, params["boundary"])
		if collectErr := collectAttachments(pm, mr); collectErr != nil {
			return nil, collectErr
		}
	}

	return pm, nil
}

func collectAttachments(pm *parsedMessage, mr *multipart.Reader) error {
	for {
		part, err := mr.NextPart()
		if errors.Is(err, io.EOF) {
			return nil
		}
		if err != nil {
			return fmt.Errorf("read MIME part: %w", err)
		}

		if collectErr := collectPartAttachment(pm, part); collectErr != nil {
			return collectErr
		}
	}
}

func collectPartAttachment(pm *parsedMessage, part *multipart.Part) error {
	contentType := part.Header.Get("Content-Type")
	mediaType, params, parseErr := mime.ParseMediaType(contentType)
	if parseErr == nil && strings.HasPrefix(strings.ToLower(mediaType), "multipart/") {
		boundary := params["boundary"]
		if boundary == "" {
			return nil
		}
		return collectAttachments(pm, multipart.NewReader(part, boundary))
	}

	disposition, dispParams, _ := mime.ParseMediaType(part.Header.Get("Content-Disposition"))
	fileName := part.FileName()
	if fileName == "" {
		fileName = dispParams["filename"]
	}
	if fileName == "" {
		return nil
	}

	content, err := io.ReadAll(part)
	if err != nil {
		return fmt.Errorf("read attachment %s: %w", fileName, err)
	}

	if contentType == "" {
		contentType = "application/octet-stream"
	}
	if disposition == "" {
		disposition = "attachment"
	}

	pm.Attachments = append(pm.Attachments, parsedAttachment{
		FileName:    filepath.Base(fileName),
		ContentType: contentType,
		ContentID:   strings.Trim(part.Header.Get("Content-Id"), "<>"),
		Disposition: disposition,
		Inline:      strings.EqualFold(disposition, "inline"),
		Content:     content,
	})

	return nil
}

func parseAddressList(header string) []string {
	if strings.TrimSpace(header) == "" {
		return nil
	}
	addrs, err := netmail.ParseAddressList(header)
	if err != nil {
		return []string{header}
	}
	out := make([]string, 0, len(addrs))
	for _, addr := range addrs {
		out = append(out, addr.Address)
	}
	return out
}

func hashContent(direction, tenantID, envelopeFrom string, envelopeRecipients []string, raw []byte) string {
	h := sha256.New()
	h.Write([]byte(direction))
	h.Write([]byte{0})
	h.Write([]byte(tenantID))
	h.Write([]byte{0})
	h.Write([]byte(envelopeFrom))
	h.Write([]byte{0})
	h.Write([]byte(strings.Join(envelopeRecipients, ",")))
	h.Write([]byte{0})
	h.Write(raw)
	return hex.EncodeToString(h.Sum(nil))
}

func safeMessageFileName(messageID string) string {
	if messageID == "" {
		return "message.eml"
	}
	safe := strings.NewReplacer("<", "", ">", "", "@", "_", "/", "_", "\\", "_").Replace(messageID)
	return safe + ".eml"
}

func tenantPrincipal(tenantID string) string {
	if tenantID == "" {
		return ""
	}
	return "org:" + tenantID
}
