#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$script_dir/common.sh"

label="${1:-demo}"
output_dir="${2:-artifacts}"

mkdir -p "$output_dir"

timestamp="$(timestamp_utc)"
report_file="$output_dir/$(slugify "$label")-context.json"

cat > "$report_file" <<EOF
{
  "label": "$label",
  "timestamp_utc": "$timestamp",
  "repository": "${GITHUB_REPOSITORY:-local}",
  "workflow": "${GITHUB_WORKFLOW:-local}",
  "job": "${GITHUB_JOB:-local}",
  "run_id": "${GITHUB_RUN_ID:-0}",
  "run_attempt": "${GITHUB_RUN_ATTEMPT:-0}",
  "actor": "${GITHUB_ACTOR:-local}",
  "event_name": "${GITHUB_EVENT_NAME:-manual}",
  "ref": "${GITHUB_REF:-refs/heads/local}",
  "sha": "${GITHUB_SHA:-local}"
}
EOF

printf 'report_file=%s\n' "$report_file"
printf 'report_name=%s\n' "$(basename "$report_file")"

