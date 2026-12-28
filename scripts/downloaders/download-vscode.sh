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

vsks_tmp=$(mktemp)
trap 'rm -f "$vsks_tmp"' EXIT
if curl -fsSL "https://github.com/transicle/vsks/releases/download/1.0.3/vsks" -o "$vsks_tmp"; then
    chmod +x "$vsks_tmp"
    "$vsks_tmp" --yes --set vira.vsc-vira-theme viraTheme.trialActivation "U3VuLCAyNyBEZWMgMjA2OSAwNDoxMDowNCBHTVQ=" || printf 'Could not apply Vira theme trial patch.\n' >&2
else
    printf 'Could not download vsks; skipping Vira theme trial patch.\n' >&2
fi
