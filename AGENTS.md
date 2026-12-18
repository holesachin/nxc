# Repository Guidelines

## Project Structure & Module Organization

This repository is being organized for multiple NixOS/Home Manager hosts. System configurations live in `hosts/`; shared user settings live in `home/shared/`, and host-specific user settings, app configs, and scripts live directly under `home/<hostname>/`. Investigations and operational notes belong in `docs/`; `flake.nix` and `flake.lock` define the configured hosts and pinned inputs.

## Build, Test, and Development Commands

Run commands from the repository root:

- `nix flake check` evaluates the flake outputs and catches Nix errors.
- `nix fmt` formats Nix files with the flake’s `nixpkgs-fmt` formatter.
- `sudo nixos-rebuild switch --impure --flake .#nixos` builds and activates the system.
- `nixos-rebuild list-generations` lists installed system generations before rollback or cleanup.

Prefer `nix build .#nixosConfigurations.<name>.config.system.build.toplevel` when you need a build-only validation without switching the running system.

## Coding Style & Naming Conventions

Use two-space indentation for new Nix and Lua code, keep shell scripts POSIX-compatible unless Bash features are required, and preserve each file’s existing style when editing legacy sections. Use lowercase, descriptive filenames; system modules use names such as `hardware.nix`, `packages.nix`, and `default.nix`.

## Testing Guidelines

There is currently no unit-test framework or coverage gate. For configuration changes, run `nix fmt`, then `nix flake check`, and build the affected host target. For scripts, exercise the changed command with representative inputs and run `shellcheck` when available.

## Commit & Pull Request Guidelines

Use Jujutsu (`jj`) rather than Git for version-control operations. Review changes with `jj status` and `jj diff`, create a commit with `jj commit -m "Short imperative summary"`, and inspect history with `jj log`. Recent commits use short imperative subjects (for example, `Fix HDMI monitor orientation by removing display transform`). Keep each change focused and describe its user-visible or operational effect. Pull requests should explain the affected host or application, list validation commands and results, call out migrations or reboot requirements, and include screenshots for visible desktop or UI changes. Never commit secrets, tokens, private keys, or machine-generated state.
