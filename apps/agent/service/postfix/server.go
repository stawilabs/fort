package postfix

import (
	"context"
	"fmt"
	"net"
	"strings"

	"github.com/pitabwire/util"
)

func serveConnections(
	ctx context.Context,
	addr string,
	serverLabel string,
	capacityMessage string,
	sema chan struct{},
	handle func(context.Context, net.Conn),
) error {
	log := util.Log(ctx)

	ln, err := (&net.ListenConfig{}).Listen(ctx, "tcp", addr)
	if err != nil {
		return fmt.Errorf("listen %s: %w", addr, err)
	}
	defer func() {
		if closeErr := ln.Close(); closeErr != nil {
			log.WithError(closeErr).Debug("listener close failed", "addr", addr)
		}
	}()

	log.Info(serverLabel, "addr", addr)

	go func() {
		<-ctx.Done()
		if closeErr := ln.Close(); closeErr != nil {
			log.WithError(closeErr).Debug("listener shutdown close failed", "addr", addr)
		}
	}()

	for {
		conn, acceptErr := ln.Accept()
		if acceptErr != nil {
			select {
			case <-ctx.Done():
				return ctx.Err()
			default:
				log.WithError(acceptErr).Error("accept failed")
				continue
			}
		}

		select {
		case sema <- struct{}{}:
			go handle(ctx, conn)
		default:
			log.Warn(capacityMessage)
			if closeErr := conn.Close(); closeErr != nil {
				log.WithError(closeErr).Debug("connection close failed")
			}
		}
	}
}

func writeLine(conn net.Conn, payload string) {
	if _, err := conn.Write([]byte(payload)); err != nil {
		// Best effort only: callers continue to degrade gracefully for postfix.
		if closeErr := conn.Close(); closeErr != nil {
			return
		}
	}
}

func sanitizeResponseValue(value string) string {
	value = strings.ReplaceAll(value, "\r", "")
	return strings.ReplaceAll(value, "\n", "")
}
