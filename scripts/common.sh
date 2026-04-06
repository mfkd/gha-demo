#!/usr/bin/env bash

set -euo pipefail

timestamp_utc() {
  date -u +"%Y-%m-%dT%H:%M:%SZ"
}

slugify() {
  printf '%s' "${1:-unknown}" | tr '[:upper:] /' '[:lower:]-' | tr -cd 'a-z0-9._-'
}

bool_string() {
  case "${1:-false}" in
    true|false)
      printf '%s\n' "$1"
      ;;
    *)
      printf 'false\n'
      ;;
  esac
}

append_summary() {
  local heading="$1"
  local body="$2"

  if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    {
      printf '## %s\n\n' "$heading"
      printf '%s\n\n' "$body"
    } >> "$GITHUB_STEP_SUMMARY"
  fi
}

