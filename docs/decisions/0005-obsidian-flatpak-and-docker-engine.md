# 0005: Adopt Obsidian via Unfiltered Flathub and Native Docker Engine (No Docker Desktop)

- **Status:** Accepted
- **Date:** 2026-12-22
- **Block:** Block 4

## Context

On the previous laptop installation, overlapping container runtimes and heavy desktop wrappers accumulated over time (such as **Docker Desktop**, which runs an entire background VM on Linux even though Linux runs containers natively), while GUI applications were installed via mixed sources (manual AppImages, RPM downloads, and Flatpaks).

We need two daily-driver tools installed cleanly and reproducibly on Fedora 45:

1. **Obsidian** for local-first Markdown knowledge management—without manually tracking AppImage updates.
2. **Docker Engine + Compose** for container workflows—native, lightweight, CLI-driven, and matching the existing aliases (`dps`, `dc`, `dcu`, `dcd`, `dcl`) in `home/dot_config/zsh/aliases.zsh`.

Conditional hardware/OS workarounds (such as the WirePlumber Bluetooth hardware-volume quirk) were deliberately separated into `docs/QUIRKS.md` so core architecture remains clean and portable.

## Decision

1. **Install `Obsidian` (`md.obsidian.Obsidian`, `1.15.1`) via unfiltered Flathub:**
   - Fedora Workstation ships with `flathub` configured as `system,filtered`, which hides proprietary/unverified Flathub apps like Obsidian.
   - Unlock full Flathub once with `sudo flatpak remote-modify --enable --no-filter flathub` and record the app ID in `packages/fedora/flatpak.txt`.
2. **Install native Docker Engine (`docker-ce 29.10.2` + `docker-compose-plugin v5.8.1`) from Docker's official Fedora repository** (no Docker Desktop):
   - Add `https://download.docker.com/linux/fedora/docker-ce.repo` via `dnf config-manager addrepo`, documented in `packages/fedora/external.txt`.
   - Install `docker-ce`, `docker-ce-cli`, `containerd.io`, `docker-buildx-plugin`, and `docker-compose-plugin`.
   - Enable `docker.service` via `systemd` and add the user to the `docker` group (`sudo usermod -aG docker "$USER"`) for passwordless local CLI usage.

## Alternatives Considered

- **Docker Desktop for Linux:** Adds a heavy Linux VM layer, closed-source GUI overhead, and licensing friction on top of a Linux host that already runs containers natively. Rejected in favor of native `docker-ce`.
- **Podman (`podman-docker`) exclusively:** Fedora includes `podman` by default and it excels for rootless OCI workloads, but some third-party devcontainers, Compose v2 features, and team tooling still expect a genuine Docker daemon socket (`/var/run/docker.sock`). Keeping native `docker-ce` avoids subtle compatibility edge cases while leaving `podman` untouched.
- **Obsidian AppImage or manual `.tar.gz`:** Works, but requires manual update checks and desktop-entry maintenance; Flatpak integrates cleanly with Wayland portals, updates via `flatpak update`, and is declaratively listed in `packages/fedora/flatpak.txt`.

## Consequences

### Positive
- Zero VM overhead for containers—native Linux cgroups/namespaces with instant `docker` and `docker compose` startup.
- Clean separation of package sources: `core.txt` (Fedora official), `copr.txt` (curated COPRs), `external.txt` (Docker official repo), and `flatpak.txt` (Flathub).
- Automatic updates for Obsidian via `flatpak update` without AppImage clutter.

### Trade-offs / Risks
- Membership in the `docker` group grants root-equivalent privileges on the local host (standard trade-off for local developer workstations) and requires a new login session (or `newgrp docker`) to take effect immediately.
- Depends on Docker's upstream Fedora repository keeping pace with new Fedora releases.

## Verification

- `flatpak list --app | grep -i obsidian` confirms `md.obsidian.Obsidian` (`1.15.1`) is installed.
- `docker --version` (`29.10.2`), `docker compose version` (`v5.8.1`), `systemctl is-enabled docker` (`enabled`), and `getent group docker` (includes user).
- After refreshing group membership (`newgrp docker` or re-login): `docker run --rm hello-world` and `dps` succeed without `sudo`.
