#!/usr/bin/env bash
# ==============================================================================
# Idempotent JetBrainsMono Nerd Font Installer
# ==============================================================================
# Purpose:
#   Installs the official JetBrainsMono Nerd Font release into
#   ~/.local/share/fonts/JetBrainsMonoNerdFont and refreshes the fontconfig cache.
#
# Why not use the distro RPM (`jetbrains-mono-fonts`)?
#   Fedora's official JetBrains Mono package omits Nerd Font glyphs (icons used
#   by Starship, Waybar, Neovim, and eza). Installing user-scoped TTF files works
#   identically on Fedora, Arch, and any other Linux distribution without sudo.
#
# Usage:
#   ./scripts/install-fonts.sh           # Install if missing (idempotent)
#   ./scripts/install-fonts.sh --force   # Re-download and reinstall
#
# See: docs/decisions/0002-terminal-kitty-and-tokyo-night.md
# ==============================================================================

set -euo pipefail

FONT_DIR="${HOME}/.local/share/fonts/JetBrainsMonoNerdFont"
MARKER_FILE="${FONT_DIR}/JetBrainsMonoNerdFont-Regular.ttf"
DOWNLOAD_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz"
FORCE=false

if [[ "${1:-}" == "--force" ]]; then
    FORCE=true
fi

if [[ -f "${MARKER_FILE}" && "${FORCE}" == false ]]; then
    echo "JetBrainsMono Nerd Font is already installed in ${FONT_DIR}. Use --force to reinstall."
    exit 0
fi

for cmd in curl tar fc-cache; do
    if ! command -v "${cmd}" >/dev/null 2>&1; then
        echo "Error: required command '${cmd}' not found." >&2
        exit 1
    fi
done

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "Downloading JetBrainsMono Nerd Font from GitHub releases..."
curl -fsSL "${DOWNLOAD_URL}" -o "${TMP_DIR}/JetBrainsMono.tar.xz"

echo "Extracting TTF font files to ${FONT_DIR}..."
mkdir -p "${FONT_DIR}"
tar -xJf "${TMP_DIR}/JetBrainsMono.tar.xz" -C "${TMP_DIR}"
find "${TMP_DIR}" -maxdepth 2 -type f -name '*.ttf' -exec cp -f {} "${FONT_DIR}/" \;

echo "Refreshing fontconfig cache..."
fc-cache -f "${HOME}/.local/share/fonts"

echo "Done! Installed $(find "${FONT_DIR}" -type f -name '*.ttf' | wc -l) font files."
