#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$script_dir/common.sh"

target_env="${1:-dev}"
run_matrix="$(bool_string "${2:-false}")"
should_fail="$(bool_string "${3:-false}")"
note="${4:-}"

append_summary "Manual Inputs" "Environment: \`$target_env\`\n\nRun matrix: \`$run_matrix\`\n\nShould fail: \`$should_fail\`\n\nNote: ${note:-<none>}"

if [[ "$should_fail" == "true" ]]; then
  printf 'manual_status=forced_failure\n'
  printf 'The manual workflow was instructed to fail.\n' >&2
  exit 1
fi

printf 'manual_status=success\n'
printf 'target_env=%s\n' "$target_env"
printf 'run_matrix=%s\n' "$run_matrix"
printf 'note=%s\n' "$note"

