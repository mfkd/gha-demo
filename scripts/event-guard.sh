#!/usr/bin/env bash

set -euo pipefail

mode="${1:-contains}"
needle="${2:-/demo-run}"
haystack="${3:-}"

case "$mode" in
  contains)
    if [[ "$haystack" == *"$needle"* ]]; then
      printf 'match=true\n'
    else
      printf 'match=false\n'
      exit 1
    fi
    ;;
  *)
    printf 'Unsupported mode: %s\n' "$mode" >&2
    exit 2
    ;;
esac

