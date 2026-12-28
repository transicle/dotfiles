#!/usr/bin/env bash
set -Eeuo pipefail

run() {
    printf '==> %s\n' "$*"
    "$@"
}

PACMAN_DEPS=(
    hyprland
    hyprpaper
    xdg-desktop-portal-hyprland
    kitty
    dolphin
    github-cli
    swaync
    copyq
    grim
    slurp
    inotify-tools
    easyeffects
    zellij
    ttf-jetbrains-mono-nerd
    otf-geist-mono-nerd
    pavucontrol
    pipewire
    pipewire-alsa
    pipewire-pulse
    waybar
    quickshell
    wireplumber
    brightnessctl
    playerctl
    polkit-gnome
    kwallet-pam
    corectrl
    wl-clipboard
    xorg-xrandr
    jq
    git
    xdg-user-dirs
    neovim
    vim
    zsh
    starship
    helix
    fastfetch
    pyright
    clang
    lua-language-server
    rust-analyzer
    nodejs
    npm
)

AUR_DEPS=(
    ulauncher
    visual-studio-code-bin
    discord-canary
    wayfreeze-git
)

run sudo pacman -S --needed --noconfirm "${PACMAN_DEPS[@]}"

npm_prefix="$HOME/.local"
export PATH="$npm_prefix/bin:$PATH"
run npm install --global --prefix "$npm_prefix" typescript typescript-language-server

ZSH_PATH=$(command -v zsh || true)

if [[ -n "$ZSH_PATH" ]]; then
    if ! grep -qx "$ZSH_PATH" /etc/shells; then
        printf '%s\n' "$ZSH_PATH" | sudo tee -a /etc/shells >/dev/null
    fi
    if [[ "${SHELL:-}" != "$ZSH_PATH" ]]; then
        run sudo chsh -s "$ZSH_PATH" "$USER"
    else
        echo "==> zsh is already the default shell"
    fi
else
    echo "==> zsh installation failed"
fi

build_aur_pkg() (
    local pkg="$1"
    local tmpdir
    tmpdir=$(mktemp -d)
    trap 'rm -rf -- "$tmpdir"' EXIT
    run git clone "https://aur.archlinux.org/$pkg.git" "$tmpdir/$pkg"
    (cd -- "$tmpdir/$pkg" && run makepkg -si --noconfirm)
)

AUR_HELPER=""

if command -v yay >/dev/null; then
    AUR_HELPER="yay"
elif command -v paru >/dev/null; then
    AUR_HELPER="paru"
else
    echo "==> No AUR helper found, bootstrapping yay"
    run sudo pacman -S --needed --noconfirm base-devel
    build_aur_pkg yay
    if command -v yay >/dev/null; then
        AUR_HELPER="yay"
    fi
fi

aur_install() {
    local pkg="$1"
    if [ -n "$AUR_HELPER" ]; then
        run "$AUR_HELPER" -S --needed --noconfirm "$pkg"
    else
        echo "==> No AUR helper available, building $pkg manually"
        build_aur_pkg "$pkg"
    fi
}

for pkg in "${AUR_DEPS[@]}"; do
    aur_install "$pkg"
done

printf '==> Installing Zen Browser\n'
zen_script=$(mktemp)
trap 'rm -f -- "$zen_script"' EXIT
run curl -fsSL -o "$zen_script" https://github.com/zen-browser/updates-server/raw/refs/heads/main/install.sh
run sh "$zen_script"

install_monaspace_krypton_font() (
    local font_dir="$HOME/.local/share/fonts/MonaspaceKrypton"
    if [[ -d "$font_dir" ]] && [[ -n "$(find "$font_dir" -maxdepth 1 -type f \( -name '*.otf' -o -name '*.ttf' \) -print -quit)" ]]; then
        echo "==> Monaspace Krypton Nerd Font is already installed in $font_dir"
        return 0
    fi

    printf '==> Installing Monaspace Krypton Nerd Font\n'
    local tmpdir
    tmpdir=$(mktemp -d)
    trap 'rm -rf -- "$tmpdir"' EXIT

    run git clone --depth=1 --filter=blob:none --sparse https://github.com/githubnext/monaspace.git "$tmpdir/monaspace"
    run git -C "$tmpdir/monaspace" sparse-checkout set "fonts/NerdFonts/Monaspace Krypton"

    mkdir -p -- "$font_dir"
    find "$tmpdir/monaspace/fonts/NerdFonts/Monaspace Krypton" -maxdepth 1 -type f \( -name '*.otf' -o -name '*.ttf' \) -exec cp -f -t "$font_dir" -- {} +

    if command -v fc-cache >/dev/null; then
        run fc-cache -f
    fi
)

install_monaspace_krypton_font

mkdir -p -- "$HOME/Downloads"
run xdg-user-dirs-update

printf '==> Setup complete\n'
printf '==> Default shell: %s\n' "$ZSH_PATH"
printf '==> Log out and back in for zsh to apply\n'
