# NixOS Configuration and Dotfiles

A personal Nix flake for two x86_64 Linux hosts, with Home Manager profiles,
desktop dotfiles, and shell utilities. The configuration combines declarative
system setup with small scripts for desktop workflows and host maintenance.

## Overview

- Two NixOS outputs: a Wayland desktop and a home lab system.
- Home Manager is integrated with both NixOS hosts and also exported as
  standalone configurations.
- A shared Home Manager module provides common shell, editor, tmux, and script
  settings; host profiles add their own packages and application configuration.
- The desktop host includes a custom IPv4 multi-WAN service using
  NetworkManager, policy routing, nftables, and conntrack marks.

## NixOS Configuration Architecture

`flake.nix` targets `x86_64-linux`. It pins Nixpkgs 26.11 for the main package
set and adds an unstable package overlay. Home Manager follows the 26.11
release; NUR, Zen Browser, and nix-search-tv are also flake inputs.

```mermaid
flowchart LR
    F[flake.nix]
    F --> D[Desktop NixOS: nixos]
    F --> L[Home lab NixOS: hxome]
    D --> HD[Home Manager: home/nixos]
    L --> HL[Home Manager: home/hxome]
    S[home/shared] --> HD
    S --> HL
    F --> SD[Standalone Home Manager outputs]
```

The `nixos` host imports its system and package modules from `hosts/nixos/` and
uses `home/nixos/` for its user profile. The `hxome` host uses
`hosts/hxome/default.nix` and `home/hxome/`. Both host definitions import a
machine-local `/etc/nixos/hardware-configuration.nix`; this file is not part of
the repository. Shared configuration is imported by both Home Manager profiles.

Home Manager links selected files from the checkout with
`mkOutOfStoreSymlink`. The shared module links Neovim, tmux, Zsh, and shared
scripts; each host module adds its own selected application configs and scripts.

## Desktop Environment and Window Manager

The `nixos` profile runs Hyprland on Wayland with XWayland support, greetd for
session startup, and Noctalia as the desktop shell. Its Lua configuration
defines monitor and workspace behavior, key bindings, application launch
actions, and Noctalia theme integration. The system is configured for hybrid
AMD/NVIDIA graphics with NVIDIA offload support.

The desktop setup also includes PipeWire with WirePlumber, GTK and Qt styling,
Alacritty and Kitty terminal configs, Rofi menus, and OBS Studio with selected
plugins. Podman and libvirt provide container and VM support. Power behavior is
configured through auto-cpufreq, zram, and host-specific battery and brightness
helpers.

## Shell and Editor Setup

Zsh is the configured login shell. Its shared startup file sets up Zinit,
autosuggestions, syntax highlighting, fzf integration, completion, and useful
development paths. Tmux is configured with vi-style copy mode, pane navigation,
session helpers, and shortcuts for tools such as `lazygit`, `jjui`, `lf`, and
Neovim.

Neovim is the shared editor configuration. It uses modular Lua files for
options, keymaps, plugins, and LSP behavior. Its configured Treesitter grammar
set includes Nix, shell, Go, TypeScript, Lua, SQL, and Markdown. A Helix
configuration is also stored under
`home/shared/config/helix/`, but the current shared Home Manager module does not
link it.

## Bash Scripts and Custom Utilities

The scripts under `home/nixos/bin/` and `home/shared/bin/` are linked into the
user's `~/.local/xbin` directory by Home Manager.

- `nxc` opens an fzf file picker for the configuration tree and simplifies
  routine Nix operations: `nxc build` rebuilds the current host's NixOS
  configuration, `nxc update` updates the flake inputs, and `nxc hm-build`
  switches the standalone Home Manager profile.
- `unimux` combines tmux sessions and project directories in an fzf picker;
  `respawn` saves and restores tmux windows, pane layouts, and working
  directories.
- `tasker` is an fzf-based task list with add, complete, restore, and delete
  actions.
- `wifi` uses NetworkManager and fzf for Wi-Fi selection. `zinput` routes Rofi
  input to configured web searches, private search, or URL and file opening.
- `hlaunch`, `monx`, and `powersave` support Hyprland window, monitor, and
  power-related workflows. Other helpers cover battery notifications,
  Bluetooth selection, web app launchers, media playback, and file conversion.

## Networking and System Services

Both NixOS hosts use NetworkManager and an enabled firewall. Tailscale is
enabled on the desktop host; the home lab host enables OpenSSH and permits TCP
port 22.

The desktop's `multi-wan.service` monitors the configured uplinks, checks IPv4
reachability, and assigns eligible new host connections round-robin across
healthy links. It uses per-uplink routing tables, nftables masquerading, and
conntrack marks to keep each connection on its selected WAN. Local and private
destinations, DNS traffic, forwarded VM/container traffic, and IPv6 keep their
existing routing behavior. The service's design, operation, and limitations are
documented in [docs/multi-wan.md](docs/multi-wan.md).

System maintenance enables automatic Nix store optimization and garbage
collection. The desktop adds fstrim, a sched-ext loader configured for
`scx_lavd`, and laptop battery/fan services.

## Development Environment

The desktop Home Manager package set includes Go, Python, Node.js, Bun, Lua,
C/C++ and CUDA tooling, Android platform tools, SQL utilities, TypeScript and Go
language tooling, and Nix search integration through nix-search-tv and fzf.
`direnv` is enabled at the system level, and Podman/libvirt are available for
container and VM workflows.

This flake does not currently define project-specific `devShells`; development
tools are installed through the desktop Home Manager and system package sets.

## Repository Structure

```text
.
├── AGENTS.md
├── flake.lock
├── flake.nix
├── docs/
│   └── multi-wan.md
├── hosts/
│   ├── hxome/
│   │   └── default.nix
│   └── nixos/
│       ├── default.nix
│       ├── multi-wan.sh
│       ├── package.nix
│       └── system.nix
└── home/
    ├── shared/       # shared Home Manager modules, configs, and scripts
    ├── hxome/        # home lab user profile
    └── nixos/        # desktop user profile, configs, and scripts
```

## Installation and Customization

These are host configurations rather than a first-install image or bootstrap
installer. Both system modules expect a host-generated
`/etc/nixos/hardware-configuration.nix`. The Home Manager profiles also expect
the checkout at `$HOME/nxc`; update their link paths and account settings when
adapting the configuration for another user or directory.

From the repository root, this evaluation command was verified against both
NixOS outputs:

```sh
nix flake check --no-build --impure
```

Choose the matching host in `flake.nix`, then customize its files under
`hosts/<host>/` and `home/<host>/`. Move reusable user settings into
`home/shared/`. Review the host's hardware assumptions and generated
hardware-configuration file before applying a system rebuild. The `nxc build`
helper in `home/shared/bin/nxc` uses the current system hostname to select the
flake output.

For generation management on an installed host, the existing workflow is:

```sh
nixos-rebuild list-generations
```
