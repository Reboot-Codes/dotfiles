# AGENTS.md — `/etc/nixos` Universal Flake

This repository manages NixOS, `nix-darwin`, and standalone Home Manager configurations for Reboot/Fitz's machines.

## Hosts & Targets

- **`custom-odin-nixos` (`x86_64-linux`, `systemType = "desktop-full"`):** Primary desktop workstation ([nixos/custom-odin-nixos/](nixos/custom-odin-nixos/)). Includes desktop apps, gaming, VFIO/KVM, `probe-rs` / HIL tooling, and local OpenCode + LM Studio.
- **`mba15-thor-osx` (`aarch64-darwin`, `systemType = "darwin-full"`):** M-series MacBook Air ([darwin/mba15-thor-osx/](darwin/mba15-thor-osx/)). Shares Home Manager config and Homebrew casks.
- **`vps-valkyrie-edge-nixos` (`x86_64-linux`, `systemType = "server"`):** Headless edge VPS ([nixos/vps-valkyrie-edge-nixos/](nixos/vps-valkyrie-edge-nixos/)) using `disko`, Caddy, Coraza WAF, Anubis, and Forgejo. GUI apps and `programs.opencode` are explicitly disabled via [common/home/configs/server.nix](common/home/configs/server.nix).
- **`temp-installer-nixos` (`x86_64-linux`, `systemType = "desktop"`):** Custom installation ISO.

## Repository Layout

- [flake.nix](flake.nix): Root flake inputs (`nixpkgs-unstable`, `nixpkgs-stable` / 26.05, `home-manager`, `nix-darwin`, `sops-nix`, `disko`, `mattpocock-skills`, `anthropic-skills`, `builderio-skills`, etc.) and system outputs.
- [nixos/default.nix](nixos/default.nix) & [darwin/default.nix](darwin/default.nix): Host registries, `specialArgs`, and `home-manager.extraSpecialArgs`. Any new flake input needed inside Home Manager **must** be forwarded in both `specialArgs` and `home-manager.extraSpecialArgs`.
- [common/home/](common/home/): Shared Home Manager configuration (`home.nix`), host-type profiles (`configs/*.nix`), package groups (`packages/*.nix`), program modules (`programs/*.nix`), and vendored/override dotfiles (`dotfiles/`).
- [common/nixos/](common/nixos/) & [common/darwin/](common/darwin/): OS-level defaults shared across hosts.
- [common/overlays/](common/overlays/) & [common/utils/](common/utils/): Nixpkgs overlays and helpers.

## Rules & Conventions

1. **Look up options before writing Nix:** Use `mcp-nixos` (`nix` tool) or inspect `.direnv/flake-inputs/` directly rather than guessing NixOS, Home Manager, or `nix-darwin` option names.
2. **Never read or expose decrypted secrets:**
   - Secrets live in [secrets.yaml](secrets.yaml) (encrypted with `sops` per [.sops.yaml](.sops.yaml)).
   - Never read `/run/secrets/` or hardcode tokens/keys in `.nix` files.
   - Reference secrets via `sops.secrets` / `sops.templates` (in host configs) and `{file:/run/secrets/...}` or `{env:...}` in application configs.
3. **Preserve cross-platform compatibility:** Changes in [common/home/home.nix](common/home/home.nix) apply to both `x86_64-linux` and `aarch64-darwin` (and headless `server.nix` unless overridden with `lib.mkForce false`). Guard Linux-only or Darwin-only options appropriately.
4. **Minimal, scoped diffs:** Do not refactor unrelated host configs or remove existing comments/TODOs unless asked.
5. **Documentation style:** Document code to the same level and in the exact same style as existing code in this repository.

## Verification Commands

Run the smallest relevant check after editing `.nix` files:

```bash
# Flake evaluation check
nix flake check

# NixOS desktop dry-build
nixos-rebuild dry-build --flake .#custom-odin-nixos

# NixOS VPS dry-build
nixos-rebuild dry-build --flake .#vps-valkyrie-edge-nixos

# macOS dry-run
nix build .#darwinConfigurations.mba15-thor-osx.system --dry-run
```

## Agent skills

### Issue tracker

Issues, when needed, are tracked in Forgejo (`Reboot-Codes/dotfiles` on `git.reboot-codes.com`), though most fixes are applied directly without filing issues. See `docs/agents/issue-tracker.md`.

### Triage labels

Default canonical triage labels (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context repo (`GLOSSARY.md` and `docs/adr/` at the repo root, created lazily when needed). See `docs/agents/domain.md`.
