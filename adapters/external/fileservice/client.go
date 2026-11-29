package fileservice

import (
	"context"
	"errors"
	"fmt"

	filesv1connect "buf.build/gen/go/antinvestor/files/connectrpc/go/v2/files/v1/filesv1connect"
	filesv1 "buf.build/gen/go/antinvestor/files/protocolbuffers/go/files/v1"
	"connectrpc.com/connect/v2"
	"github.com/antinvestor/common/v3"
	"github.com/antinvestor/common/v3/connection"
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
	c, err := connection.NewServiceClient(ctx, cfg, target, filesv1connect.NewFilesServiceClient)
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

	stream, err := c.client.UploadContent(ctx)
	if err != nil {
		return nil, fmt.Errorf("open upload stream: %w", err)
	}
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

	if resp == nil {
		return nil, connect.NewError(connect.CodeUnknown, "files service returned empty response")
	}

	if req.OrganizationID != "" {
		_, err = c.client.GrantAccess(ctx, &filesv1.GrantAccessRequest{
			MediaId: resp.GetMediaId(),
			Grant: &filesv1.AccessGrant{
				PrincipalId:   req.OrganizationID,
				PrincipalType: filesv1.PrincipalType_PRINCIPAL_TYPE_ORGANIZATION,
				Role:          filesv1.AccessRole_ACCESS_ROLE_READER,
			},
			IdempotencyKey: req.IdempotencyKey + ":grant",
		})
		if err != nil {
			return nil, fmt.Errorf("grant files access: %w", err)
		}
	}

	return &StoredFile{
		MediaID:    resp.GetMediaId(),
		ServerName: resp.GetServerName(),
		ContentURI: resp.GetContentUri(),
	}, nil
}
