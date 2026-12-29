#!/usr/bin/env bash
# ==============================================================================
# One-Command Idempotent Fedora Workstation Bootstrap & Full Sync
# ==============================================================================
# Purpose:
#   Reproduces the entire Fedora 45 Workstation setup in one command directly
#   from the declarative manifests in `packages/fedora/` and `chezmoi`:
#     1. Core DNF packages (`packages/fedora/core.txt`)
#     2. Curated COPR repositories (`packages/fedora/copr.txt`)
#     3. Unfiltered Flathub + Flatpak apps (`packages/fedora/flatpak.txt`)
#     4. External vendor repos + Docker Engine (`packages/fedora/external.txt`)
#     5. JetBrainsMono Nerd Font (`scripts/install-fonts.sh`)
#     6. Dotfiles, live theme engine, GNOME settings, avatar & wallpapers (`chezmoi`)
#     7. Default login shell (`zsh`) & Neovim plugin sync (`lazy.nvim`)
#
# Usage:
#   ./scripts/bootstrap-fedora.sh                  # Full install / sync
#   ./scripts/bootstrap-fedora.sh --skip-packages  # Only fonts, chezmoi, GNOME & Neovim
#   ./scripts/bootstrap-fedora.sh --help           # Show usage
#
# See: docs/INSTALL.md & docs/decisions/0007-gnome-automation-multimonitor-wallpapers-and-bootstrap.md
# ==============================================================================

set -euo pipefail

SKIP_PACKAGES=false
GITHUB_USER="carloamezcua"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --skip-packages)
      SKIP_PACKAGES=true
      shift
      ;;
    --user)
      GITHUB_USER="${2:?Missing value for --user}"
      shift 2
      ;;
    --help|-h)
      sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown option: $1 (try --help)" >&2
      exit 1
      ;;
  esac
done

log() {
  printf '\n\033[1;34m==>\033[0m \033[1m%s\033[0m\n' "$*"
}

warn() {
  printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2
}

parse_list_file() {
  local file="$1"
  [[ -f "$file" ]] || return 0
  # Strip inline `#` comments, trim whitespace, drop empty lines
  sed -e 's/#.*$//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' "$file" | awk 'NF'
}

# Verify Fedora environment
if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  source /etc/os-release
  if [[ "${ID:-}" != "fedora" ]]; then
    warn "Detected distro '${ID:-unknown}'. This bootstrap script targets Fedora."
  fi
fi

# Resolve repository root (works when run from repo or downloaded standalone)
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$SCRIPT_DIR/../.chezmoiroot" ]]; then
  REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
else
  REPO_DIR="$HOME/.local/share/chezmoi"
fi

# ------------------------------------------------------------------------------
# 1. Foundation (`git`, `chezmoi`, `gh`) & Repository Checkout
# ------------------------------------------------------------------------------
if [[ "$SKIP_PACKAGES" == false ]]; then
  missing_base=()
  for tool in git chezmoi gh curl; do
    command -v "$tool" >/dev/null 2>&1 || missing_base+=("$tool")
  done
  if (( ${#missing_base[@]} > 0 )); then
    log "Installing bootstrap prerequisites: ${missing_base[*]}"
    sudo dnf install -y "${missing_base[@]}"
  fi
fi

if [[ ! -d "$REPO_DIR/.git" ]]; then
  log "Initializing chezmoi repository from GitHub ($GITHUB_USER/dotfiles)"
  chezmoi init "$GITHUB_USER"
  REPO_DIR="$HOME/.local/share/chezmoi"
fi

# Keep ~/Proyectos/dotfiles symlink pointing to canonical chezmoi source
mkdir -p "$HOME/Proyectos"
ln -sfn "$REPO_DIR" "$HOME/Proyectos/dotfiles"

# ------------------------------------------------------------------------------
# 2. Declarative Fedora Packages (DNF, COPR, Flatpak, External/Docker)
# ------------------------------------------------------------------------------
if [[ "$SKIP_PACKAGES" == false ]]; then
  PKG_DIR="$REPO_DIR/packages/fedora"

  # 2a. Core official Fedora packages
  mapfile -t core_pkgs < <(parse_list_file "$PKG_DIR/core.txt")
  if (( ${#core_pkgs[@]} > 0 )); then
    log "Installing core Fedora packages (${#core_pkgs[@]} entries)"
    sudo dnf install -y "${core_pkgs[@]}"
  fi

  # 2b. Curated COPR repositories (`<copr-repo> : <packages>`)
  while IFS= read -r line; do
    copr_repo="$(awk -F':' '{print $1}' <<<"$line" | xargs)"
    copr_pkgs_str="$(awk -F':' '{print $2}' <<<"$line" | xargs)"
    [[ -n "$copr_repo" && -n "$copr_pkgs_str" ]] || continue
    read -ra copr_pkgs <<<"$copr_pkgs_str"
    log "Enabling COPR '$copr_repo' and installing: ${copr_pkgs[*]}"
    sudo dnf copr enable -y "$copr_repo"
    sudo dnf install -y "${copr_pkgs[@]}"
  done < <(parse_list_file "$PKG_DIR/copr.txt")

  # 2c. External vendor repositories (`<repo-url> : <packages>`)
  while IFS= read -r line; do
    repo_url="$(sed -E 's/[[:space:]]+:[[:space:]]+.*$//' <<<"$line" | xargs)"
    ext_pkgs_str="$(sed -E 's/^.*[[:space:]]+:[[:space:]]+//' <<<"$line" | xargs)"
    [[ -n "$repo_url" && -n "$ext_pkgs_str" ]] || continue
    read -ra ext_pkgs <<<"$ext_pkgs_str"
    log "Adding vendor repo '$repo_url' and installing: ${ext_pkgs[*]}"
    sudo dnf config-manager addrepo --overwrite --from-repofile="$repo_url"
    sudo dnf install -y "${ext_pkgs[@]}"
  done < <(parse_list_file "$PKG_DIR/external.txt")

  # Enable Docker daemon & user group if docker-ce was installed
  if command -v docker >/dev/null 2>&1; then
    log "Ensuring Docker daemon is enabled and '$USER' is in group 'docker'"
    sudo systemctl enable --now docker
    if ! id -nG "$USER" | grep -qw docker; then
      sudo usermod -aG docker "$USER"
      NEEDS_RELOGIN=true
    fi
  fi

  # 2d. Unfiltered Flathub + Flatpak applications
  mapfile -t flatpak_apps < <(parse_list_file "$PKG_DIR/flatpak.txt")
  if (( ${#flatpak_apps[@]} > 0 )) && command -v flatpak >/dev/null 2>&1; then
    log "Enabling unfiltered Flathub and installing Flatpak apps (${#flatpak_apps[@]} entries)"
    sudo flatpak remote-modify --enable --no-filter flathub || \
      flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install -y flathub "${flatpak_apps[@]}"
  fi
fi

# ------------------------------------------------------------------------------
# 3. Typography (JetBrainsMono Nerd Font)
# ------------------------------------------------------------------------------
if [[ -x "$REPO_DIR/scripts/install-fonts.sh" ]]; then
  log "Ensuring JetBrainsMono Nerd Font is installed"
  "$REPO_DIR/scripts/install-fonts.sh"
fi

# ------------------------------------------------------------------------------
# 4. Apply Dotfiles, Live Theme Engine & GNOME Module via `chezmoi`
# ------------------------------------------------------------------------------
if [[ ! -f "$HOME/.config/chezmoi/chezmoi.toml" ]]; then
  log "Running initial chezmoi setup & applying dotfiles"
  chezmoi init --apply --verbose
else
  log "Applying dotfiles and triggering GNOME/theme hooks via chezmoi"
  chezmoi apply --verbose
fi

# Explicitly re-sync avatar & active theme wallpaper/accent (idempotent)
[[ -x "$HOME/.local/bin/avatar-apply" ]] && "$HOME/.local/bin/avatar-apply" || true
[[ -x "$HOME/.local/bin/theme-switch" ]] && "$HOME/.local/bin/theme-switch" --refresh || true

# ------------------------------------------------------------------------------
# 5. Default Login Shell (`zsh`)
# ------------------------------------------------------------------------------
if [[ -x /usr/bin/zsh ]]; then
  current_shell="$(getent passwd "$USER" | cut -d: -f7)"
  if [[ "$current_shell" != "/usr/bin/zsh" ]]; then
    log "Setting default login shell to /usr/bin/zsh"
    chsh -s /usr/bin/zsh || sudo usermod -s /usr/bin/zsh "$USER"
    NEEDS_RELOGIN=true
  fi
fi

# ------------------------------------------------------------------------------
# 6. Neovim Plugin Sync (`lazy.nvim`)
# ------------------------------------------------------------------------------
if command -v nvim >/dev/null 2>&1; then
  log "Syncing Neovim plugins headlessly"
  nvim --headless "+Lazy! sync" +qa || warn "Neovim headless sync skipped (offline?)"
fi

log "Bootstrap & sync complete!"
if [[ "${NEEDS_RELOGIN:-false}" == true ]]; then
  warn "Log out and back in once so your new login shell / docker group takes effect."
fi
