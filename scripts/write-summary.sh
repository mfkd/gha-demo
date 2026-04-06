#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$script_dir/common.sh"

heading="${1:-Demo Summary}"
body="${2:-No summary content provided.}"

append_summary "$heading" "$body"

