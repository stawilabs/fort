package main

import (
	"context"
	"net/http"
	"time"

	"github.com/pitabwire/frame"
	fconfig "github.com/pitabwire/frame/config"
	"github.com/pitabwire/util"

	appconfig "github.com/antinvestor/stawi-email/apps/agent/config"
	"github.com/antinvestor/stawi-email/apps/agent/service/logtail"
	"github.com/antinvestor/stawi-email/apps/agent/service/postfix"
	"github.com/antinvestor/stawi-email/apps/agent/service/upstream"
)

func main() {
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
	httpClient := &http.Client{Timeout: 10 * time.Second}
	client := upstream.NewClient(httpClient, cfg.ControlPlaneURI)

	// Start policy server
	policyServer := postfix.NewPolicyServer(client, cfg.PolicyServerPort)
	go func() {
		if policyErr := policyServer.Serve(ctx); policyErr != nil {
			log.WithError(policyErr).Error("policy server exited")
		}
	}()

	// Start transport map server
	transportMap := postfix.NewTransportMap(client, cfg.TransportMapPort)
	go func() {
		if tmErr := transportMap.Serve(ctx); tmErr != nil {
			log.WithError(tmErr).Error("transport map server exited")
		}
	}()

	// Start log tailer
	nodeID := util.IDString()
	tailer := logtail.NewTailer(client, cfg.MailLogPath, nodeID)
	go func() {
		if tailErr := tailer.Run(ctx); tailErr != nil {
			log.WithError(tailErr).Error("log tailer exited")
		}
	}()

	// Start heartbeat loop
	go func() {
		ticker := time.NewTicker(30 * time.Second)
		defer ticker.Stop()
		for {
			select {
			case <-ctx.Done():
				return
			case <-ticker.C:
				if hbErr := client.Heartbeat(ctx, nodeID); hbErr != nil {
					log.WithError(hbErr).Warn("heartbeat failed")
				}
			}
		}
	}()

	// Run frame service (blocks until shutdown)
	if err := svc.Run(ctx, ""); err != nil {
		log.WithError(err).Fatal("agent service exited with error")
	}
}
