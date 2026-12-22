# Arch Linux Package Manifests (Future Adapter)

This directory reserves the multi-distro extension point for **Arch Linux**.

When porting these dotfiles to Arch Linux, mirror the Fedora manifest structure using:

- `pacman.txt` — Official Arch repository packages (`core` + `desktop` equivalents of `packages/fedora/core.txt` and `packages/fedora/desktop.txt`).
- `aur.txt` — Curated AUR packages (equivalent to `packages/fedora/copr.txt`, e.g., when a package is not in `extra`).
- `flatpak.txt` — Shared Flathub application IDs (identical across distros).

Templates inside `home/` can target Arch-specific behavior via `{{ if eq .distro "arch" }}`.
