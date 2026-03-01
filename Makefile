.PHONY: generate build test test-unit lint dev stop fmt clean

generate:
	buf generate proto/deliverability/v1

build: generate
	go build -o bin/control-plane ./apps/control-plane/cmd/
	go build -o bin/agent ./apps/agent/cmd/

test:
	go test -p 1 -v ./... -timeout=5m

test-unit:
	go test -v ./pkg/... ./internal/... -timeout=30s

lint:
	golangci-lint run --timeout=5m

dev:
	docker compose -f deploy/docker/docker-compose.yml up -d

stop:
	docker compose -f deploy/docker/docker-compose.yml down

fmt:
	goimports -w .
	golines -w .

clean:
	rm -rf bin/ gen/ coverage.out
