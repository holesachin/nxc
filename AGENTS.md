# Repository Guidelines

## Project Structure & Module Organization

This repository is a NixOS/Home Manager flake. Machine-specific system modules live in `hosts/nixos/` (desktop) and `hosts/hxpine/` (headless server), with hardware and package modules alongside each host. User-level packages and Home Manager settings are in `home/`. Application dotfiles are grouped under `config/`, and executable shell utilities are in `bin/`. Investigations and operational notes belong in `docs/`; `flake.nix` and `flake.lock` define the available configurations and pinned inputs.

## Build, Test, and Development Commands

Run commands from the repository root:

- `nix flake check` evaluates the flake outputs and catches Nix errors.
- `nix fmt` formats Nix files with the flake’s `nixpkgs-fmt` formatter.
- `sudo nixos-rebuild switch --impure --flake .#nixos` builds and activates the desktop system.
- `sudo nixos-rebuild switch --impure --flake .#hxpine` builds and activates the headless profile.
- `nixos-rebuild list-generations` lists installed system generations before rollback or cleanup.

Prefer `nix build .#nixosConfigurations.<name>.config.system.build.toplevel` when you need a build-only validation without switching the running system.

## Coding Style & Naming Conventions

Use two-space indentation for new Nix and Lua code, keep shell scripts POSIX-compatible unless Bash features are required, and preserve each file’s existing style when editing legacy sections. Use lowercase, descriptive filenames; host modules use names such as `hardware.nix`, `packages.nix`, and `default.nix`. Keep reusable settings in modules rather than duplicating them across host profiles.

## Testing Guidelines

There is currently no unit-test framework or coverage gate. For configuration changes, run `nix fmt`, then `nix flake check`, and build the affected host target. For scripts, exercise the changed command with representative inputs and run `shellcheck` when available.

## Commit & Pull Request Guidelines

Use Jujutsu (`jj`) rather than Git for version-control operations. Review changes with `jj status` and `jj diff`, create a commit with `jj commit -m "Short imperative summary"`, and inspect history with `jj log`. Recent commits use short imperative subjects (for example, `Fix HDMI monitor orientation by removing display transform`). Keep each change focused and describe its user-visible or operational effect. Pull requests should explain the affected host or application, list validation commands and results, call out migrations or reboot requirements, and include screenshots for visible desktop or UI changes. Never commit secrets, tokens, private keys, or machine-generated state.
