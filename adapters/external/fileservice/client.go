package fileservice

import (
	"context"
	"errors"
	"fmt"

	filesv1connect "buf.build/gen/go/antinvestor/files/connectrpc/go/files/v1/filesv1connect"
	filesv1 "buf.build/gen/go/antinvestor/files/protocolbuffers/go/files/v1"
	"connectrpc.com/connect"
	"github.com/antinvestor/apis/go/common"
	filesapi "github.com/antinvestor/apis/go/files"
	"google.golang.org/protobuf/types/known/structpb"
)

const uploadChunkSize = 256 * 1024

type StoredFile struct {
	MediaID    string
	ServerName string
	ContentURI string
}

type UploadRequest struct {
	FileName       string
	ContentType    string
	Content        []byte
	OrganizationID string
	Labels         map[string]string
	IdempotencyKey string
}

type Client struct {
	client filesv1connect.FilesServiceClient
}

func NewClient(ctx context.Context, cfg any, target common.ServiceTarget) (*Client, error) {
	c, err := filesapi.NewClient(ctx, cfg, target)
	if err != nil {
		return nil, err
	}
	return &Client{client: c}, nil
}

func (c *Client) Upload(ctx context.Context, req UploadRequest) (*StoredFile, error) {
	if c == nil || c.client == nil {
		return nil, errors.New("files service client not configured")
	}

	properties, err := structpb.NewStruct(map[string]any{
		"source": "stawi-email",
	})
	if err != nil {
		return nil, fmt.Errorf("build file properties: %w", err)
	}

	stream := c.client.UploadContent(ctx)
	if sendErr := stream.Send(&filesv1.UploadContentRequest{
		Data: &filesv1.UploadContentRequest_Metadata{
			Metadata: &filesv1.UploadMetadata{
				Filename:       req.FileName,
				ContentType:    req.ContentType,
				TotalSize:      int64(len(req.Content)),
				OrganizationId: req.OrganizationID,
				Properties:     properties,
				Labels:         req.Labels,
			},
		},
		IdempotencyKey: req.IdempotencyKey,
	}); sendErr != nil {
		return nil, fmt.Errorf("send upload metadata: %w", sendErr)
	}

	for start := 0; start < len(req.Content); start += uploadChunkSize {
		end := start + uploadChunkSize
		if end > len(req.Content) {
			end = len(req.Content)
		}
		if sendErr := stream.Send(&filesv1.UploadContentRequest{
			Data: &filesv1.UploadContentRequest_Chunk{
				Chunk: req.Content[start:end],
			},
			IdempotencyKey: req.IdempotencyKey,
		}); sendErr != nil {
			return nil, fmt.Errorf("send upload chunk: %w", sendErr)
		}
	}

	resp, err := stream.CloseAndReceive()
	if err != nil {
		return nil, fmt.Errorf("complete upload: %w", err)
	}

	if resp.Msg == nil {
		return nil, connect.NewError(connect.CodeUnknown, errors.New("files service returned empty response"))
	}

	if req.OrganizationID != "" {
		_, err = c.client.GrantAccess(ctx, connect.NewRequest(&filesv1.GrantAccessRequest{
			MediaId: resp.Msg.GetMediaId(),
			Grant: &filesv1.AccessGrant{
				PrincipalId:   req.OrganizationID,
				PrincipalType: filesv1.PrincipalType_PRINCIPAL_TYPE_ORGANIZATION,
				Role:          filesv1.AccessRole_ACCESS_ROLE_READER,
			},
			IdempotencyKey: req.IdempotencyKey + ":grant",
		}))
		if err != nil {
			return nil, fmt.Errorf("grant files access: %w", err)
		}
	}

	return &StoredFile{
		MediaID:    resp.Msg.GetMediaId(),
		ServerName: resp.Msg.GetServerName(),
		ContentURI: resp.Msg.GetContentUri(),
	}, nil
}
