#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$SCRIPT_DIR/../lib.sh"
REPO_ROOT=$(cd -- "$SCRIPT_DIR/../.." && pwd)

install_config "$REPO_ROOT/vscode/settings.json" "$HOME/.config/Code/User/settings.json"

if ! command -v code >/dev/null 2>&1; then
    printf 'VS Code is not installed; skipping extensions.\n' >&2
    exit 0
fi

while IFS= read -r extension || [[ -n "$extension" ]]; do
    [[ -n "$extension" ]] || continue
    code --install-extension "$extension" </dev/null || printf 'Could not install VS Code extension: %s\n' "$extension" >&2
done < "$REPO_ROOT/vscode/extensions.txt"
