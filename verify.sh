#!/usr/bin/env bash
# verify.sh — check the repository and the live Security Watch state.
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
pass=0
fail=0

ok()  { printf '  PASS  %s\n' "$1"; pass=$((pass + 1)); }
bad() { printf '  FAIL  %s\n' "$1"; fail=$((fail + 1)); }
check() {
  local name="$1"
  shift
  if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi
}

echo "== repository =="
for f in "$REPO"/bin/*; do
  check "bash syntax: $(basename "$f")" bash -n "$f"
done
for f in "$REPO"/install.sh "$REPO"/verify.sh; do
  check "bash syntax: $(basename "$f")" bash -n "$f"
done
check "systemd user units parse" systemd-analyze verify \
  "$REPO"/systemd/*.service "$REPO"/systemd/*.timer
check "rules.conf has 12 rules" test "$(grep -cvE '^[[:space:]]*(#|$)' "$REPO/config/rules.conf")" -eq 12
check "rules: persistence rule matches crontab REPLACE" \
  grep -q 'crontab.*REPLACE|CREATE|DELETE|INSTALL|BEGIN EDIT' "$REPO/config/rules.conf"

echo "== live state =="
check "watcher service enabled" systemctl --user is-enabled omarchy-security-watch.service
check "watcher service active" systemctl --user is-active omarchy-security-watch.service
check "timers enabled" systemctl --user is-enabled \
  omarchy-security-integrity.timer omarchy-security-intel.timer \
  omarchy-security-summary.timer omarchy-health-check.timer
check "status JSON reports ok + 0 alerts + active watcher" \
  bash -c 'omarchy-security status --json | jq -e ".level == \"ok\" and .alerts == 0 and .watcher == \"active\""'
check "integrity baseline clean" \
  bash -c 'omarchy-security-integrity 2>&1 | grep -q "Integrity check: no changes"'
check "intel feeds populated" \
  bash -c 'omarchy-security status --json | jq -e ".feeds > 0"'

echo
printf 'security-watch: %d passed, %d failed\n' "$pass" "$fail"
(( fail == 0 ))
