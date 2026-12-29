# ==============================================================================
# Modular Zsh Aliases (managed by chezmoi -> ~/.config/zsh/aliases.zsh)
# ==============================================================================
# Kept intentionally small and transparent — every alias here earns its place.

# --- Modern File Listing (`eza`) ----------------------------------------------
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -la --icons --git --group-directories-first'
    alias la='eza -a --icons --group-directories-first'
    alias lt='eza --tree --level=2 --icons --group-directories-first'
fi

# --- Safer / Cleaner Core Shortcuts -------------------------------------------
alias cls='clear'
alias ..='cd ..'
alias ...='cd ../..'

# --- Git Shortcuts ------------------------------------------------------------
alias gs='git status -sb'
alias ga='git add'
alias gc='git commit'
alias gd='git diff'
alias gl='git log --oneline --graph -n 15'
alias gp='git push'

# --- Docker / Compose Shortcuts (ready for Block 4) ---------------------------
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias dc='docker compose'
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dcl='docker compose logs -f'

# --- chezmoi Dotfiles Shortcuts -----------------------------------------------
alias cz='chezmoi'
alias czs='chezmoi status'
alias czd='chezmoi diff'
alias cza='chezmoi apply --verbose'
alias czu='chezmoi update --verbose'
alias cze='chezmoi edit'
alias czcd='chezmoi cd'

# --- Live Theme & Wallpaper Switcher ------------------------------------------
alias theme='theme-switch'
alias wp='wallpaper-apply --from-theme'
alias dotfiles-sync='$HOME/.local/share/chezmoi/scripts/bootstrap-fedora.sh'
