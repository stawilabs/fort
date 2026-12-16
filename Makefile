.PHONY: generate build test test-unit lint dev stop fmt clean publish-sdk publish-ui

generate:
	buf generate proto/deliverability/v1
	scripts/prune-dart-wkt.sh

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

# This repository holds two publishable packages. Never run
# `flutter pub publish` at the root: pick the package.
publish-sdk: ## Publish sdk/dart/deliverability to pub.dev
	cd sdk/dart/deliverability && dart pub publish

publish-ui: ## Publish the Fort Flutter admin UI (ui/) to pub.dev
	cd ui && flutter pub publish
