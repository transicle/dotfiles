#!/usr/bin/env bash
set -u

WAYFREEZE="${HOME}/.local/bin/wayfreeze"
if [ ! -x "$WAYFREEZE" ]; then
    WAYFREEZE="$(command -v wayfreeze 2>/dev/null || true)"
fi

do_capture() {
    local mode="$1"
    local geom file
    local slurp_args=()

    if [ "$mode" = "output" ]; then
        slurp_args=(-o)
    fi

    # Always unfreeze when capture finishes or is cancelled
    trap 'pkill -x wayfreeze 2>/dev/null || true' EXIT

    geom="$(slurp "${slurp_args[@]}")" || exit 0
    [ -n "$geom" ] || exit 0

    mkdir -p "$HOME/Pictures"
    file="$HOME/Pictures/screenshot-$(date +%s).png"
    grim -g "$geom" "$file" || exit 1
    wl-copy < "$file"
}

case "${1:-}" in
    --capture)
        do_capture region
        exit 0
        ;;
    --capture-output)
        do_capture output
        exit 0
        ;;
    -o|--output)
        CAPTURE_FLAG="--capture-output"
        ;;
    *)
        CAPTURE_FLAG="--capture"
        ;;
esac

# Prevent overlapping screenshot sessions
if pgrep -x wayfreeze >/dev/null 2>&1 || pgrep -x slurp >/dev/null 2>&1; then
    exit 0
fi

if [ -n "$WAYFREEZE" ]; then
    exec "$WAYFREEZE" --after-freeze-cmd "$0 $CAPTURE_FLAG"
else
    if [ "$CAPTURE_FLAG" = "--capture-output" ]; then
        do_capture output
    else
        do_capture region
    fi
fi
