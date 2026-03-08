package main

import (
	"context"
	"errors"
	"fmt"
	"math"
	"net/http"
	"os"
	"time"

	"github.com/antinvestor/apis/go/common"
	commonconnection "github.com/antinvestor/apis/go/common/connection"
	"github.com/pitabwire/frame"
	fconfig "github.com/pitabwire/frame/config"
	"github.com/pitabwire/util"
	"golang.org/x/sync/errgroup"

	appconfig "github.com/antinvestor/stawi-email/apps/agent/config"
	"github.com/antinvestor/stawi-email/apps/agent/service/logtail"
	"github.com/antinvestor/stawi-email/apps/agent/service/postfix"
	"github.com/antinvestor/stawi-email/apps/agent/service/upstream"
)

const (
	registrationRetryInterval = 30 * time.Second
	controlPlaneTimeout       = 10 * time.Second
)

func main() { //nolint:gocognit,funlen // Service startup wires multiple long-running subsystems together.
	ctx := context.Background()

	cfg, err := fconfig.LoadWithOIDC[appconfig.Config](ctx)
	if err != nil {
		util.Log(ctx).WithError(err).Fatal("failed to load configuration")
	}

	if cfg.Name() == "" {
		cfg.ServiceName = "stawi-email-agent"
	}

	ctx, svc := frame.NewServiceWithContext(ctx,
		frame.WithConfig(&cfg),
	)
	defer svc.Stop(ctx)
	log := util.Log(ctx)

	// Create upstream client
	httpClient, controlPlaneURI, err := controlPlaneClient(ctx, cfg)
	if err != nil {
		log.WithError(err).Fatal("failed to configure control plane client")
	}
	client := upstream.NewClient(httpClient, controlPlaneURI)
	nodeHostname := cfg.NodeHostname
	if nodeHostname == "" {
		host, hostErr := os.Hostname()
		if hostErr != nil {
			log.WithError(hostErr).Fatal("failed to resolve node hostname")
		}
		nodeHostname = host
	}
	nodeIDCh := make(chan string, 1)
	group, groupCtx := errgroup.WithContext(ctx)

	// Start policy server
	policyServer := postfix.NewPolicyServer(
		client,
		cfg.PolicyServerPort,
		cfg.MaxConcurrentConnections,
		cfg.ListenerIdleTimeout(),
	)

	// Start transport map server
	transportMap := postfix.NewTransportMap(
		client,
		cfg.TransportMapPort,
		cfg.MaxConcurrentConnections,
		cfg.ListenerIdleTimeout(),
	)

	// Start log tailer
	tailerFactory := func(nodeID string) (*logtail.Tailer, error) {
		return logtail.NewTailer(client, cfg.MailLogPath, nodeID, cfg.MailEventSpoolDir)
	}
	_, err = tailerFactory(nodeHostname)
	if err != nil {
		log.WithError(err).Fatal("failed to initialize log tailer")
	}

	group.Go(func() error {
		return runSubsystem(groupCtx, "policy server", policyServer.Serve)
	})
	group.Go(func() error {
		return runSubsystem(groupCtx, "transport map", transportMap.Serve)
	})
	group.Go(func() error {
		nodeID := nodeHostname
		select {
		case resolvedNodeID := <-nodeIDCh:
			if resolvedNodeID != "" {
				nodeID = resolvedNodeID
			}
		case <-groupCtx.Done():
			return nil
		}
		tailer, tailerErr := tailerFactory(nodeID)
		if tailerErr != nil {
			return tailerErr
		}
		return runSubsystem(groupCtx, "log tailer", tailer.Run)
	})
	group.Go(func() error {
		ticker := time.NewTicker(registrationRetryInterval)
		defer ticker.Stop()

		var nodeID string
		for {
			if nodeID == "" {
				registeredID, regErr := client.RegisterNode(
					groupCtx,
					cfg.NodeType,
					nodeHostname,
					mustInt32(cfg.PolicyServerPort),
				)
				if regErr != nil {
					log.WithError(regErr).Warn("failed to register node with control plane, retrying")
				} else if registeredID != "" {
					nodeID = registeredID
					select {
					case nodeIDCh <- nodeID:
					default:
					}
				}
			}

			select {
			case <-groupCtx.Done():
				return nil
			case <-ticker.C:
				if nodeID == "" {
					continue
				}
				if hbErr := client.Heartbeat(groupCtx, nodeID); hbErr != nil {
					log.WithError(hbErr).Warn("heartbeat failed")
					nodeID = ""
				}
			}
		}
	})
	group.Go(func() error {
		return runSubsystem(groupCtx, "frame service", func(runCtx context.Context) error {
			return svc.Run(runCtx, "")
		})
	})

	if waitErr := group.Wait(); waitErr != nil {
		log.WithError(waitErr).Fatal("agent service exited with error")
	}
}

func controlPlaneClient(ctx context.Context, cfg appconfig.Config) (*http.Client, string, error) {
	service, err := commonconnection.NewServiceHTTPClient(ctx, cfg, common.ServiceTarget{
		Endpoint:              cfg.ControlPlaneURI,
		WorkloadAPITargetPath: cfg.ControlPlaneWorkloadAPITargetPath,
	})
	if err != nil {
		return nil, "", err
	}

	if service.Client == nil {
		return &http.Client{Timeout: controlPlaneTimeout}, service.Endpoint, nil
	}

	service.Client.Timeout = controlPlaneTimeout
	return service.Client, service.Endpoint, nil
}

func runSubsystem(ctx context.Context, name string, fn func(context.Context) error) error {
	err := fn(ctx)
	if err == nil || errors.Is(err, context.Canceled) {
		return nil
	}
	return fmt.Errorf("%s exited: %w", name, err)
}

func mustInt32(value int) int32 {
	if value > math.MaxInt32 || value < math.MinInt32 {
		panic(fmt.Sprintf("int32 overflow: %d", value))
	}

	return int32(value)
}
