#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
env_file="${STAWI_PIPE_ENV:-/etc/stawi/postfix-ingest.env}"

if [[ -f "$env_file" ]]; then
  # shellcheck disable=SC1090
  source "$env_file"
fi

if [[ $# -lt 2 ]]; then
  echo "usage: $0 ENVELOPE_FROM RECIPIENT [RECIPIENT ...]" >&2
  exit 64
fi

if [[ -z "${STAWI_INGEST_URL:-}" ]]; then
  echo "STAWI_INGEST_URL is required" >&2
  exit 75
fi

if [[ -z "${STAWI_TENANT_ID:-}" ]]; then
  echo "STAWI_TENANT_ID is required" >&2
  exit 75
fi

sender="$1"
shift

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
cat >"$tmp"

export ENVELOPE_FROM="$sender"

for attempt in 1 2 3; do
  if cat "$tmp" | "${script_dir}/ingest-rfc822.sh" "$STAWI_TENANT_ID" "$@"; then
    exit 0
  fi
  sleep "$attempt"
done

exit 75
