# nix-configs

Declarative NixOS and Home Manager configuration managed via Nix Flakes for two distinct hosts.

## Repository Layout

- **`hosts/pc/`** — x86_64 desktop running NixOS + Home Manager, and KDE Plasma.
  - **[`ai/`](./hosts/pc/ai/)** — Local LLM inference (`llama.cpp` + ROCm) and integrated AI services.
- **`hosts/malina/`** — aarch64 Raspberry Pi 3 server running Home Assistant, Mosquitto, Zigbee2MQTT, Matter server (Podman), and Uptime Kuma.
- **`common/`** — Shared configurations used across both hosts (system locale, sops-encrypted secrets, monitoring).

## Quick Links

- **[BUILD.md](./BUILD.md)** — Build, deployment, and testing commands.
- **[AGENTS.md](./AGENTS.md)** — Architectural guidelines and instructions for AI assistants.
- **[TODO.md](./TODO.md)** — Temporary workarounds to revert after nixpkgs updates.
