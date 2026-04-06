#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$script_dir/common.sh"

scope="${1:-default}"
cache_dir=".demo-cache"
cache_file="$cache_dir/$(slugify "$scope").txt"

mkdir -p "$cache_dir"

if [[ -f "$cache_file" ]]; then
  printf 'cache_status=hit\n'
else
  printf 'seeded_at=%s\n' "$(timestamp_utc)" > "$cache_file"
  printf 'scope=%s\n' "$scope" >> "$cache_file"
  printf 'cache_status=miss\n'
fi

printf 'cache_file=%s\n' "$cache_file"

