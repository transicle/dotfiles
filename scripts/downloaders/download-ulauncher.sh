#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$SCRIPT_DIR/../lib.sh"
REPO_ROOT=$(cd -- "$SCRIPT_DIR/../.." && pwd)

ulauncher_service_active=0
ulauncher_was_running=0

if command -v systemctl >/dev/null 2>&1 && systemctl --user is-active --quiet ulauncher.service 2>/dev/null; then
    ulauncher_service_active=1
    systemctl --user stop ulauncher.service
elif pgrep -u "$USER" -f '/usr/bin/ulauncher($| )' >/dev/null 2>&1; then
    ulauncher_was_running=1
    pkill -u "$USER" -f '/usr/bin/ulauncher($| )' || true
    for _ in {1..20}; do
        pgrep -u "$USER" -f '/usr/bin/ulauncher($| )' >/dev/null 2>&1 || break
        sleep 0.1
    done
fi

install_config "$REPO_ROOT/ulauncher" "$HOME/.config/ulauncher"

if [[ "$ulauncher_service_active" -eq 1 ]]; then
    systemctl --user start ulauncher.service
elif [[ "$ulauncher_was_running" -eq 1 ]] && command -v ulauncher >/dev/null 2>&1 && [[ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]]; then
    nohup ulauncher --hide-window --no-window-shadow </dev/null >/dev/null 2>&1 &
fi
