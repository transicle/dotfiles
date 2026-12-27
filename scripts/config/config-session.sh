#!/usr/bin/env bash
set -Eeuo pipefail

SESSION_NAME="hyprland"
SESSION_DISPLAY_NAME="Hyprland"
SESSION_DESKTOP="/usr/share/wayland-sessions/hyprland.desktop"

if [[ ! -f "$SESSION_DESKTOP" ]]; then
    printf 'Hyprland session file not found at %s; skipping default session setup.\n' "$SESSION_DESKTOP" >&2
    exit 0
fi

TARGET_USER="${SUDO_USER:-${USER:-$(id -un)}}"
TARGET_UID="$(id -u "$TARGET_USER")"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
TARGET_HOME="${TARGET_HOME:-$HOME}"

DM_SERVICE=""
if [[ -L /etc/systemd/system/display-manager.service ]]; then
    DM_SERVICE="$(basename -- "$(readlink -f /etc/systemd/system/display-manager.service)")"
fi

set_ini_key() {
    local file="$1"
    local section="$2"
    local key="$3"
    local value="$4"
    local use_sudo="${5:-0}"
    local tmp
    local file_exists=0

    if [[ "$use_sudo" -eq 1 ]]; then
        sudo test -f "$file" && file_exists=1
    elif [[ -f "$file" ]]; then
        file_exists=1
    fi

    tmp="$(mktemp)"
    if [[ "$file_exists" -eq 1 ]]; then
        local -a awk_cmd=(awk)
        if [[ "$use_sudo" -eq 1 ]]; then
            awk_cmd=(sudo awk)
        fi
        "${awk_cmd[@]}" -v section="[$section]" -v key="$key" -v val="$value" '
            BEGIN { in_sec = 0; found_sec = 0; replaced = 0 }
            {
                if ($0 ~ /^[[:space:]]*\[.*\]/) {
                    if (in_sec && !replaced) {
                        print key "=" val
                        replaced = 1
                    }
                    in_sec = ($0 == section)
                    if (in_sec) found_sec = 1
                    print
                    next
                }
                if (in_sec && $0 ~ "^[[:space:]]*" key "[[:space:]]*=") {
                    print key "=" val
                    replaced = 1
                    next
                }
                print
            }
            END {
                if (!found_sec) {
                    if (NR > 0) print ""
                    print section
                    print key "=" val
                } else if (in_sec && !replaced) {
                    print key "=" val
                }
            }
        ' "$file" > "$tmp"
    else
        printf '[%s]\n%s=%s\n' "$section" "$key" "$value" > "$tmp"
    fi

    if [[ "$use_sudo" -eq 1 ]]; then
        sudo install -D -m 644 "$tmp" "$file"
    else
        install -D -m 644 "$tmp" "$file"
    fi
    rm -f -- "$tmp"
}

set_ini_key "$TARGET_HOME/.dmrc" "Desktop" "Session" "$SESSION_NAME" 0

if [[ -d /var/lib/AccountsService/users || "$DM_SERVICE" == "gdm.service" || "$DM_SERVICE" == "gdm3.service" ]]; then
    ACCOUNTS_FILE="/var/lib/AccountsService/users/$TARGET_USER"
    sudo mkdir -p /var/lib/AccountsService/users
    set_ini_key "$ACCOUNTS_FILE" "User" "Session" "$SESSION_NAME" 1
    set_ini_key "$ACCOUNTS_FILE" "User" "XSession" "$SESSION_NAME" 1
    set_ini_key "$ACCOUNTS_FILE" "User" "SystemAccount" "false" 1
    printf '==> Configured AccountsService default session for %s\n' "$TARGET_USER"
fi

if [[ "$DM_SERVICE" == "cosmic-greeter.service" || -d /var/lib/cosmic-greeter ]]; then
    if [[ "$TARGET_UID" =~ ^[1-9][0-9]*$ ]]; then
        COSMIC_CONFIG_DIR="/var/lib/cosmic-greeter/.config/cosmic/com.system76.CosmicGreeter/v1"
        TMP_USER="$(mktemp)"
        TMP_USERS="$(mktemp)"
        printf 'Some(%s)\n' "$TARGET_UID" > "$TMP_USER"
        printf '{\n    %s: (\n        uid: %s,\n        last_session: Some("%s"),\n    ),\n}\n' "$TARGET_UID" "$TARGET_UID" "$SESSION_DISPLAY_NAME" > "$TMP_USERS"
        sudo mkdir -p "$COSMIC_CONFIG_DIR"
        sudo install -m 644 "$TMP_USER" "$COSMIC_CONFIG_DIR/last_user"
        sudo install -m 644 "$TMP_USERS" "$COSMIC_CONFIG_DIR/users"
        if id cosmic-greeter >/dev/null 2>&1; then
            sudo chown -R cosmic-greeter:cosmic-greeter /var/lib/cosmic-greeter/.config
        fi
        rm -f -- "$TMP_USER" "$TMP_USERS"
        printf '==> Configured cosmic-greeter default session to %s\n' "$SESSION_DISPLAY_NAME"
    fi
fi

if [[ "$DM_SERVICE" == "sddm.service" || -f /var/lib/sddm/state.conf ]]; then
    SDDM_STATE="/var/lib/sddm/state.conf"
    sudo mkdir -p /var/lib/sddm
    set_ini_key "$SDDM_STATE" "Last" "User" "$TARGET_USER" 1
    set_ini_key "$SDDM_STATE" "Last" "Session" "$SESSION_DESKTOP" 1
    if id sddm >/dev/null 2>&1; then
        sudo chown sddm:sddm "$SDDM_STATE"
    fi
    printf '==> Configured SDDM default session to %s\n' "$SESSION_DESKTOP"
fi

if [[ "$DM_SERVICE" == "lightdm.service" ]]; then
    TMP_LIGHTDM="$(mktemp)"
    printf '[Seat:*]\nuser-session=%s\n' "$SESSION_NAME" > "$TMP_LIGHTDM"
    sudo install -D -m 644 "$TMP_LIGHTDM" /etc/lightdm/lightdm.conf.d/50-hyprland.conf
    rm -f -- "$TMP_LIGHTDM"
    printf '==> Configured LightDM default session to %s\n' "$SESSION_NAME"
fi
