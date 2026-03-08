#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: $0 TENANT_ID [recipient ...]" >&2
  exit 1
fi

if [[ -z "${STAWI_INGEST_URL:-}" ]]; then
  echo "STAWI_INGEST_URL is required" >&2
  exit 1
fi

tenant_id="$1"
shift || true

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
cat >"$tmp"

curl_args=(
  -fsS
  -X POST
  "${STAWI_INGEST_URL%/}/v1/messages/outbound"
  -F "tenant_id=${tenant_id}"
  -F "message=@${tmp};type=message/rfc822"
)

if [[ -n "${MAIL_INGRESS_TOKEN:-}" ]]; then
  curl_args+=(-H "X-Ingress-Token: ${MAIL_INGRESS_TOKEN}")
fi

if [[ -n "${ENVELOPE_FROM:-}" ]]; then
  curl_args+=(-F "envelope_from=${ENVELOPE_FROM}")
fi

for recipient in "$@"; do
  curl_args+=(-F "envelope_recipient=${recipient}")
done

exec curl "${curl_args[@]}"
