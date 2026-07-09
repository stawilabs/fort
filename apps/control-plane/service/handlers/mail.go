package handlers

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"strings"

	"connectrpc.com/connect"
	"github.com/pitabwire/frame/v2/security"

	"github.com/stawilabs/fort/apps/control-plane/service/business/mail"
	"github.com/stawilabs/fort/apps/control-plane/service/models"
)

type MailServer struct {
	manager        *mail.Manager
	ingressToken   string
	maxMessageSize int64
}

const defaultMaxMessageSize = 25 * 1024 * 1024

func NewMailServer(manager *mail.Manager, ingressToken string, maxMessageSize int64) *MailServer {
	if maxMessageSize <= 0 {
		maxMessageSize = defaultMaxMessageSize
	}
	return &MailServer{
		manager:        manager,
		ingressToken:   ingressToken,
		maxMessageSize: maxMessageSize,
	}
}

func (s *MailServer) inbound(w http.ResponseWriter, r *http.Request) {
	tenantID, err := s.authorize(r)
	if err != nil {
		http.Error(w, err.Error(), http.StatusUnauthorized)
		return
	}
	if r.Method != http.MethodPost {
		http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
		return
	}
	envelopeFrom, recipients, raw, err := s.readMessageRequest(w, r)
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	if tenantID == "" {
		tenantID = r.FormValue("tenant_id")
	}
	msg, atts, storeErr := s.manager.StoreInbound(r.Context(), tenantID, envelopeFrom, recipients, raw)
	if storeErr != nil {
		http.Error(w, storeErr.Error(), http.StatusBadGateway)
		return
	}
	writeJSON(w, http.StatusAccepted, messageResponse(msg, atts))
}

func (s *MailServer) outbound(w http.ResponseWriter, r *http.Request) {
	tenantID, err := s.authorize(r)
	if err != nil {
		http.Error(w, err.Error(), http.StatusUnauthorized)
		return
	}
	if r.Method != http.MethodPost {
		http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
		return
	}
	envelopeFrom, recipients, raw, err := s.readMessageRequest(w, r)
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	if tenantID == "" {
		tenantID = r.FormValue("tenant_id")
	}
	sendNow := !strings.EqualFold(r.FormValue("send_now"), "false")
	msg, atts, submitErr := s.manager.SubmitOutbound(r.Context(), tenantID, envelopeFrom, recipients, raw, sendNow)
	if submitErr != nil {
		http.Error(w, submitErr.Error(), http.StatusBadGateway)
		return
	}
	writeJSON(w, http.StatusAccepted, messageResponse(msg, atts))
}

func (s *MailServer) getMessage(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodGet {
		http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
		return
	}
	if _, err := s.authorize(r); err != nil {
		http.Error(w, err.Error(), http.StatusUnauthorized)
		return
	}
	id := strings.TrimPrefix(r.URL.Path, "/v1/messages/")
	if id == "" || id == "inbound" || id == "outbound" {
		http.Error(w, "message id is required", http.StatusBadRequest)
		return
	}
	msg, atts, err := s.manager.GetMessage(r.Context(), id)
	if err != nil {
		http.Error(w, err.Error(), http.StatusNotFound)
		return
	}
	writeJSON(w, http.StatusOK, messageResponse(msg, atts))
}

func (s *MailServer) authorize(r *http.Request) (string, error) {
	if claims := security.ClaimsFromContext(r.Context()); claims != nil {
		tenantID := claims.GetTenantID()
		if tenantID == "" {
			return "", connect.NewError(connect.CodePermissionDenied, errors.New("tenant ID not found in claims"))
		}
		return tenantID, nil
	}
	if s.ingressToken != "" && r.Header.Get("X-Ingress-Token") == s.ingressToken {
		return "", nil
	}
	if s.ingressToken == "" {
		return "", nil
	}
	return "", errors.New("missing or invalid ingress token")
}

func (s *MailServer) readMessageRequest(w http.ResponseWriter, r *http.Request) (string, []string, []byte, error) {
	r.Body = http.MaxBytesReader(w, r.Body, s.maxMessageSize)
	contentType := r.Header.Get("Content-Type")
	if strings.HasPrefix(contentType, "multipart/form-data") {
		//nolint:gosec // body is capped by http.MaxBytesReader(s.maxMessageSize) above; parsing cannot exceed it.
		if err := r.ParseMultipartForm(s.maxMessageSize); err != nil {
			return "", nil, nil, fmt.Errorf("parse multipart form: %w", err)
		}
		file, _, err := r.FormFile("message")
		if err != nil {
			return "", nil, nil, errors.New("message file is required")
		}
		defer file.Close()
		raw, err := io.ReadAll(file)
		if err != nil {
			return "", nil, nil, fmt.Errorf("read message file: %w", err)
		}
		return r.FormValue("envelope_from"), normalizeRecipients(r.MultipartForm.Value["envelope_recipient"]), raw, nil
	}
	raw, err := io.ReadAll(r.Body)
	if err != nil {
		return "", nil, nil, fmt.Errorf("read message body: %w", err)
	}
	return r.URL.Query().Get("envelope_from"), normalizeRecipients(r.URL.Query()["envelope_recipient"]), raw, nil
}

func normalizeRecipients(values []string) []string {
	out := make([]string, 0, len(values))
	for _, v := range values {
		for _, part := range strings.Split(v, ",") {
			if trimmed := strings.TrimSpace(part); trimmed != "" {
				out = append(out, trimmed)
			}
		}
	}
	return out
}

type messageHTTPResponse struct {
	ID                 string                    `json:"id"`
	TenantID           string                    `json:"tenant_id"`
	Direction          string                    `json:"direction"`
	MessageID          string                    `json:"message_id"`
	EnvelopeFrom       string                    `json:"envelope_from"`
	EnvelopeRecipients []string                  `json:"envelope_recipients"`
	HeaderFrom         string                    `json:"header_from"`
	HeaderTo           []string                  `json:"header_to"`
	Subject            string                    `json:"subject"`
	RawMediaID         string                    `json:"raw_media_id"`
	RawContentURI      string                    `json:"raw_content_uri"`
	Status             string                    `json:"status"`
	LastError          string                    `json:"last_error"`
	Attachments        []messageAttachmentResult `json:"attachments"`
}

type messageAttachmentResult struct {
	ID          string `json:"id"`
	FileName    string `json:"file_name"`
	ContentType string `json:"content_type"`
	ContentID   string `json:"content_id"`
	Disposition string `json:"disposition"`
	Inline      bool   `json:"inline"`
	SizeBytes   int64  `json:"size_bytes"`
	MediaID     string `json:"media_id"`
	ContentURI  string `json:"content_uri"`
}

func messageResponse(msg *models.MailMessage, atts []*models.MessageAttachment) messageHTTPResponse {
	var envelopeRecipients []string
	_ = json.Unmarshal([]byte(msg.EnvelopeRecipients), &envelopeRecipients)
	var headerTo []string
	_ = json.Unmarshal([]byte(msg.HeaderTo), &headerTo)

	out := messageHTTPResponse{
		ID:                 msg.GetID(),
		TenantID:           msg.TenantID,
		Direction:          msg.Direction,
		MessageID:          msg.MessageID,
		EnvelopeFrom:       msg.EnvelopeFrom,
		EnvelopeRecipients: envelopeRecipients,
		HeaderFrom:         msg.HeaderFrom,
		HeaderTo:           headerTo,
		Subject:            msg.Subject,
		RawMediaID:         msg.RawMediaID,
		RawContentURI:      msg.RawContentURI,
		Status:             msg.Status,
		LastError:          msg.LastError,
		Attachments:        make([]messageAttachmentResult, 0, len(atts)),
	}
	for _, att := range atts {
		out.Attachments = append(out.Attachments, messageAttachmentResult{
			ID:          att.GetID(),
			FileName:    att.FileName,
			ContentType: att.ContentType,
			ContentID:   att.ContentID,
			Disposition: att.Disposition,
			Inline:      att.Inline,
			SizeBytes:   att.SizeBytes,
			MediaID:     att.MediaID,
			ContentURI:  att.ContentURI,
		})
	}
	return out
}
