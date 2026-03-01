package handlers

import (
	"context"
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"net/http"

	"connectrpc.com/connect"

	"github.com/antinvestor/stawi-email/apps/control-plane/service/business/feedback"
	"github.com/antinvestor/stawi-email/gen/go/deliverability/v1/deliverabilityv1connect"
	"github.com/pitabwire/frame/datastore/pool"
)

const maxWebhookBodySize = 10 * 1024 * 1024 // 10MB

// NewRouter creates the HTTP router with all Connect RPC handlers and REST webhooks.
func NewRouter(
	deliverabilityServer *DeliverabilityServer,
	agentServer *AgentServer,
	dmarcIngester *feedback.DMARCIngester,
	interceptors []connect.Interceptor,
	webhookSecret string,
	dbPool pool.Pool,
) *http.ServeMux {
	mux := http.NewServeMux()

	// Connect RPC handlers
	opts := []connect.HandlerOption{}
	if len(interceptors) > 0 {
		opts = append(opts, connect.WithInterceptors(interceptors...))
	}

	deliverabilityPath, deliverabilityHandler := deliverabilityv1connect.NewDeliverabilityServiceHandler(
		deliverabilityServer,
		opts...,
	)
	mux.Handle(deliverabilityPath, deliverabilityHandler)

	agentPath, agentHandler := deliverabilityv1connect.NewAgentServiceHandler(
		agentServer,
		opts...,
	)
	mux.Handle(agentPath, agentHandler)

	// REST webhook endpoints
	mux.HandleFunc("/webhooks/dmarc-report", dmarcReportWebhook(dmarcIngester, webhookSecret))

	// Health check
	mux.HandleFunc("/health", healthCheck(dbPool))

	return mux
}

// dmarcReportWebhook handles incoming DMARC aggregate reports via HTTP POST.
// Protected by HMAC signature verification when webhook secret is configured.
func dmarcReportWebhook(ingester *feedback.DMARCIngester, secret string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
			return
		}

		body, err := io.ReadAll(io.LimitReader(r.Body, maxWebhookBodySize))
		if err != nil {
			http.Error(w, "failed to read body", http.StatusBadRequest)
			return
		}
		defer r.Body.Close()

		if int64(len(body)) >= maxWebhookBodySize {
			http.Error(w, "request body too large", http.StatusRequestEntityTooLarge)
			return
		}

		// Verify HMAC signature when secret is configured
		if secret != "" {
			sig := r.Header.Get("X-Signature")
			if sig == "" {
				http.Error(w, "missing X-Signature header", http.StatusUnauthorized)
				return
			}
			mac := hmac.New(sha256.New, []byte(secret))
			mac.Write(body)
			expectedSig := hex.EncodeToString(mac.Sum(nil))
			if !hmac.Equal([]byte(sig), []byte(expectedSig)) {
				http.Error(w, "invalid signature", http.StatusUnauthorized)
				return
			}
		}

		count, err := ingester.ProcessReport(r.Context(), body)
		if err != nil {
			http.Error(w, "failed to process report: "+err.Error(), http.StatusInternalServerError)
			return
		}

		w.WriteHeader(http.StatusOK)
		fmt.Fprintf(w, "processed %d records", count)
	}
}

func healthCheck(dbPool pool.Pool) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		ctx := r.Context()
		status := map[string]string{"status": "ok"}
		httpCode := http.StatusOK

		if err := checkDB(ctx, dbPool); err != nil {
			status["status"] = "degraded"
			status["database"] = err.Error()
			httpCode = http.StatusServiceUnavailable
		} else {
			status["database"] = "ok"
		}

		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(httpCode)
		json.NewEncoder(w).Encode(status)
	}
}

func checkDB(ctx context.Context, dbPool pool.Pool) error {
	if dbPool == nil {
		return fmt.Errorf("database pool not configured")
	}
	db := dbPool.DB(ctx, true)
	sqlDB, err := db.DB()
	if err != nil {
		return fmt.Errorf("get sql.DB: %w", err)
	}
	if err := sqlDB.PingContext(ctx); err != nil {
		return fmt.Errorf("ping: %w", err)
	}
	return nil
}
