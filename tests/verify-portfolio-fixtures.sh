#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/curl" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
url=${!#}
if [[ "${FIXTURE_MODE:-ok}" == transport ]]; then exit 7; fi
while (( $# )); do
  if [[ "$1" == --dump-header ]]; then
    cat > "$2" <<'HEADERS'
HTTP/2 200
content-security-policy: default-src 'self'; frame-ancestors 'none'
x-content-type-options: nosniff
x-frame-options: DENY
referrer-policy: strict-origin-when-cross-origin
permissions-policy: camera=(), microphone=()
x-permitted-cross-domain-policies: none
HEADERS
    if [[ "${FIXTURE_MODE:-ok}" == missing-header ]]; then
      sed -i '/^x-frame-options:/d' "$2"
    fi
    exit 0
  fi
  shift
done
if [[ "$url" == */test123 && "${FIXTURE_MODE:-ok}" != bad-status ]]; then
  printf 404
else
  printf 200
fi
STUB
chmod +x "$tmp/curl"
export PATH="$tmp:$PATH"
run_case(){
  local mode="$1" expected="$2" rc=0
  FIXTURE_MODE="$mode" bash "$root/examples/verify-portfolio.sh" https://example.invalid >"$tmp/output" 2>&1 || rc=$?
  if [[ "$rc" != "$expected" ]]; then cat "$tmp/output"; exit 1; fi
  printf 'PASS fixture %s, exit %s\n' "$mode" "$rc"
}
run_case ok 0
run_case bad-status 1
run_case missing-header 1
run_case transport 1
