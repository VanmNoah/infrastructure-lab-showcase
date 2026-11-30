#!/usr/bin/env bash
# Read-only public endpoint verification. Never changes the host.
set -euo pipefail
base=${1:-}
base=${base%/}
if [[ ! "$base" =~ ^https://[a-zA-Z0-9.-]+$ ]]; then
  printf '%s\n' 'Usage: verify-portfolio.sh https://hostname' >&2
  exit 2
fi
headers=$(mktemp)
trap 'rm -f -- "$headers"' EXIT
failed=0
for path in / /profile /nl/profile /robots.txt /sitemap.xml /favicon.ico /test123; do
  expected=200
  [[ "$path" != /test123 ]] || expected=404
  if code=$(curl --silent --show-error --max-time 15 --proto '=https' --output /dev/null --write-out '%{http_code}' -- "$base$path"); then
    if [[ "$code" == "$expected" ]]; then
      printf 'PASS %s %s\n' "$code" "$path"
    else
      printf 'FAIL %s expected %s, received %s\n' "$path" "$expected" "$code" >&2
      failed=1
    fi
  else
    printf 'FAIL transport %s\n' "$path" >&2
    failed=1
  fi
done
if curl --silent --show-error --fail --max-time 15 --proto '=https' --dump-header "$headers" --output /dev/null -- "$base/"; then
  for header in 'content-security-policy:.*frame-ancestors' 'x-content-type-options: nosniff' 'x-frame-options: DENY' 'referrer-policy: strict-origin-when-cross-origin' 'permissions-policy:.*camera=\(\)' 'x-permitted-cross-domain-policies: none'; do
    if grep -Eiq "^$header" "$headers"; then
      printf 'PASS header %s\n' "${header%%:*}"
    else
      printf 'FAIL header %s\n' "${header%%:*}" >&2
      failed=1
    fi
  done
else
  printf '%s\n' 'FAIL homepage header request' >&2
  failed=1
fi
exit "$failed"
