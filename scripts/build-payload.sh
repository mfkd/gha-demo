#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$script_dir/common.sh"

label="${1:-demo}"
source_name="${2:-workflow}"
note="${3:-}"
priority="${4:-normal}"

timestamp="$(timestamp_utc)"

cat <<EOF
{
  "label": "$label",
  "source": "$source_name",
  "note": "$note",
  "priority": "$priority",
  "timestamp_utc": "$timestamp"
}
EOF

