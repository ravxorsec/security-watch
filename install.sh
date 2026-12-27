#!/usr/bin/env bash
# install.sh — install Security Watch from this repository into the user session.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy-security"
UNIT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"

mkdir -p "$BIN_DIR" "$CONF_DIR" "$UNIT_DIR"

for f in omarchy-security omarchy-security-watch omarchy-security-integrity omarchy-health-check; do
  install -m 755 "$REPO/bin/$f" "$BIN_DIR/$f"
done

for c in rules.conf integrity.paths; do
  if [[ -e "$CONF_DIR/$c" && ${FORCE:-0} != 1 ]]; then
    echo "keep existing $CONF_DIR/$c (FORCE=1 to replace)"
  else
    install -m 644 "$REPO/config/$c" "$CONF_DIR/$c"
  fi
done
for c in settings.conf intel.conf; do
  if [[ -e "$CONF_DIR/$c" && ${FORCE:-0} != 1 ]]; then
    echo "keep existing $CONF_DIR/$c (FORCE=1 to replace)"
  else
    install -m 600 "$REPO/config/$c" "$CONF_DIR/$c"
  fi
done

for u in "$REPO"/systemd/*.service "$REPO"/systemd/*.timer; do
  install -m 644 "$u" "$UNIT_DIR/$(basename "$u")"
done

systemctl --user daemon-reload
systemctl --user enable --now omarchy-security-watch.service
systemctl --user enable --now \
  omarchy-security-integrity.timer \
  omarchy-security-intel.timer \
  omarchy-security-summary.timer \
  omarchy-health-check.timer

echo "Security Watch installed. Check with: omarchy-security status"
