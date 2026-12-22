# Declarative Package Manifests

Every package installed as part of this environment is recorded here by distribution and source type so the system remains reproducible and auditable.

## Directory Convention

```text
packages/
├── fedora/
│   ├── core.txt      # Official Fedora DNF packages (CLI, shell, editor, utilities)
│   ├── desktop.txt   # Official Fedora DNF packages for Hyprland / Wayland UI (added in Blocks 5–7)
│   ├── copr.txt      # Curated COPR repositories and the packages installed from each
│   ├── external.txt  # Audited vendor `.repo` sources (e.g. Docker Engine)
│   └── flatpak.txt   # Flathub application IDs (added in Block 4)
└── arch/
    └── README.md     # Extension contract for future Arch Linux support
```

## Format Rules

- One package name per line.
- Blank lines and lines starting with `#` are ignored (allowing inline documentation for every package).
- To install from a plain manifest on Fedora:
  ```bash
  grep -vE '^\s*(#|$)' packages/fedora/core.txt | xargs sudo dnf install -y
  ```
