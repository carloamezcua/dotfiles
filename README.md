# dotfiles

A **minimalist, modern, hyper-documented, and portable** Linux dotfiles repository managed with [`chezmoi`](https://www.chezmoi.io/).

Every configuration file, package choice, and system tweak in this repository exists for a documented reason. There are no black-box frameworks, stray `.bak` files, or unrecorded decisions.

## Core Principles

1. **Zero Black Boxes:** Every non-trivial architectural or tooling decision is recorded as a numbered Architecture Decision Record (ADR) under [`docs/decisions/`](docs/decisions/).
2. **Incremental & Verified:** Built block by block from a clean Fedora 45 Workstation installation—each block is documented, tested live, and committed cleanly before moving to the next.
3. **Portable by Design:**
   - **Multi-machine:** Single source of truth adapting automatically between `desktop` and `laptop` profiles via `chezmoi` templates.
   - **Multi-distro ready:** Declarative package manifests under `packages/<distro>/` (implemented for **Fedora**, structured for future **Arch Linux** support).
   - **Multi-DE ready:** Built around Fedora Workstation (**GNOME**), with modular toggle points controlled by local feature flags.
4. **Public-Safe Security:** No secrets, SSH keys, tokens, or personal Git identity are ever committed. Machine-local data lives exclusively in `~/.config/chezmoi/chezmoi.toml`.
5. **Visual Cohesion:** Cohesive multi-theme system (**Tokyo Night** default + soft-dark **EVA-01** with live switching via `theme-switch`) paired with **JetBrainsMono Nerd Font** across terminal, prompt, shell, and editor.

## Repository Layout

```text
dotfiles/
├── .chezmoiroot          # Points chezmoi to home/ so docs & manifests stay out of $HOME
├── README.md             # Project overview and quickstart
├── CHEATSHEET.md         # Living quick reference for commands and keybindings
├── docs/
│   ├── INSTALL.md        # Exact chronological installation & verification guide
│   ├── ROADMAP.md        # Genesis plan, hardware baselines, and incremental build log
│   ├── QUIRKS.md         # Optional OS, driver, and hardware workarounds
│   └── decisions/        # Architecture Decision Records (ADRs)
├── packages/
│   ├── README.md         # Package manifest conventions
│   ├── fedora/           # Declarative Fedora manifests (dnf, flatpak, copr)
│   └── arch/             # Future Arch Linux adapter contract
├── scripts/              # Modular bootstrap helpers
└── home/                 # Source directory deployed to $HOME by chezmoi
    ├── .chezmoi.toml.tmpl
    ├── .chezmoiignore
    └── dot_gitconfig.tmpl
```

## Quickstart (Fresh Machine)

1. Install `git`, `chezmoi`, and `gh` using your distribution's package manager (on Fedora: `sudo dnf install -y git chezmoi gh`).
2. Initialize and preview before applying anything:
   ```bash
   chezmoi init carloamezcua
   chezmoi diff
   ```
3. Apply the configuration once the diff looks right:
   ```bash
   chezmoi apply --verbose
   ```
4. Authenticate GitHub CLI:
   ```bash
   gh auth login
   ```

## Documentation Index

- **[Step-by-Step Installation Guide](docs/INSTALL.md)** — Exact chronological commands to reproduce the full setup on a clean machine.
- **[Genesis Plan & Build Roadmap](docs/ROADMAP.md)** — How this repository was started, target machine baselines, and block-by-block progress.
- **[Architecture Decision Records](docs/decisions/)** — Detailed rationale behind every tool and trade-off.
- **[System Quirks & Optional Workarounds](docs/QUIRKS.md)** — Conditional hardware/OS fixes (Bluetooth volume, GPU drivers) kept separate from core configs.
- **[Cheatsheet](CHEATSHEET.md)** — Daily `chezmoi`, Git, shell, Neovim, and theme-switcher shortcuts.
- **[Package Manifests](packages/README.md)** — Declarative software lists by distribution.
