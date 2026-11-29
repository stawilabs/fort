package upstream

import (
	"context"
	"net/http"

	"connectrpc.com/connect/v2"
	"connectrpc.com/connect/v2/connecthttp"

	deliverabilityv1 "github.com/stawilabs/fort/gen/go/deliverability/v1"
	"github.com/stawilabs/fort/gen/go/deliverability/v1/deliverabilityv1connect"
)

// Client wraps the AgentService Connect RPC client for the control plane.
type Client struct {
	agent          deliverabilityv1connect.AgentServiceClient
	deliverability deliverabilityv1connect.DeliverabilityServiceClient
}

// NewClient creates a new upstream client connected to the control plane.
func NewClient(httpClient *http.Client, controlPlaneURI string) *Client {
	cli := connect.NewClient(connecthttp.NewTransport(httpClient, controlPlaneURI))
	return &Client{
		agent:          deliverabilityv1connect.NewAgentServiceClient(cli),
		deliverability: deliverabilityv1connect.NewDeliverabilityServiceClient(cli),
	}
}

// RegisterNode creates or refreshes a stable node registration and returns the canonical node ID.
func (c *Client) RegisterNode(ctx context.Context, nodeType, hostname string, agentPort int32) (string, error) {
	resp, err := c.deliverability.RegisterNode(ctx, &deliverabilityv1.RegisterNodeRequest{
		NodeType:  nodeType,
		Hostname:  hostname,
		AgentPort: agentPort,
	})
	if err != nil {
		return "", err
	}
	if resp.GetData() == nil {
		return "", nil
	}
	return resp.GetData().GetId(), nil
}

// PolicyCheck delegates a Postfix policy check to the control plane.
func (c *Client) PolicyCheck(
	ctx context.Context,
	sender, recipient, clientAddr, saslUser, queueID string,
) (string, string, error) {
	resp, err := c.agent.PolicyCheck(ctx, &deliverabilityv1.PolicyCheckRequest{
		Sender:        sender,
		Recipient:     recipient,
		ClientAddress: clientAddr,
		SaslUsername:  saslUser,
		QueueId:       queueID,
	})
	if err != nil {
		return "DUNNO", "control_plane_error", err
	}
	return resp.GetAction(), resp.GetReason(), nil
}

// ReportDelivery sends delivery events to the control plane.
func (c *Client) ReportDelivery(ctx context.Context, events []*deliverabilityv1.DeliveryEvent) (int32, error) {
	resp, err := c.agent.ReportDelivery(ctx, &deliverabilityv1.ReportDeliveryRequest{
		Events: events,
	})
	if err != nil {
		return 0, err
	}
	return resp.GetAccepted(), nil
}

// GetRouting resolves routing for a sender/recipient domain pair.
func (c *Client) GetRouting(ctx context.Context, senderDomain, recipientDomain string) (string, string, error) {
	resp, err := c.agent.GetRouting(ctx, &deliverabilityv1.GetRoutingRequest{
		SenderDomain:    senderDomain,
		RecipientDomain: recipientDomain,
	})
	if err != nil {
		return "smtp", "", err
	}
	return resp.GetTransport(), resp.GetPoolId(), nil
}

// Heartbeat sends a heartbeat to the control plane.
func (c *Client) Heartbeat(ctx context.Context, nodeID string) error {
	_, err := c.agent.Heartbeat(ctx, &deliverabilityv1.NodeHeartbeatRequest{
		NodeId: nodeID,
	})
	return err
}
