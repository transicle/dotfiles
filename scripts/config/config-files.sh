#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$SCRIPT_DIR/../lib.sh"

run() {
    printf '==> %s\n' "$*"
    "$@"
}

mkdir -p "$HOME/Videos"
mkdir -p "$HOME/Pictures"

run xdg-user-dirs-update
run xdg-user-dirs-update --set VIDEOS "$HOME/Videos"
run xdg-user-dirs-update --set PICTURES "$HOME/Pictures"