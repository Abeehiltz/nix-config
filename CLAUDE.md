# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview
A Nix flake that manages:
- **abeeNix**: NixOS desktop (x86_64). Umbriel is the active compositor and Noctalia is the shell. The niri modules are still imported on both the system side and the Home Manager side. Hyprland modules exist but are not imported.
- **BabeeMac**: nix-darwin (aarch64-darwin). Never build BabeeMac (darwin or home config) on abeeNix: it needs a Mac.
- **glance**, **dmz-reverse-proxy**: NixOS Proxmox LXC containers, built on abeeNix and deployed remotely.

**Shells:** the user's interactive shell is Fish. Commands you show the user should be Fish syntax. Your own Bash tool runs bash, so commands you run yourself use bash syntax. Every command below works in both. When a command takes a path, start it with `./`.

## Commands
- Build the desktop system: `nixos-rebuild build --flake .#abeeNix`
- Build Home Manager: `nix build '.#homeConfigurations."abee@abeeNix".activationPackage'`
- Build a server: `nixos-rebuild build --flake .#glance` (or `.#dmz-reverse-proxy`)
- Flake check: `nix flake check`. This does **not** evaluate `homeConfigurations` or `darwinConfigurations`, so it can't stand in for the Home Manager build.
- Format one file: `nix fmt ./path/to/file.nix` (formatter is nixfmt-rs)
- Format all: `find . -name '*.nix' -not -path './.git/*' -print0 | xargs -0 nix fmt --` (add `--check` after `--` to check without writing)
- Deploy servers: `./update_servers.sh` runs `nixos-rebuild switch --target-host abee@<server> --build-host localhost --sudo` for each server.

Never run `switch`, `sudo`, deploys, or `nix flake update` yourself. Ask the user to run them.

### Verification (required after editing any `.nix` file)
1. `git add` new files, because flakes only see tracked files.
2. Format the files you edited.
3. `nix flake check`.
4. Build every config your change touches:
   - `modules/home-manager/**` or `home/abee/abeeNix/**`: the Home Manager build
   - `modules/nixos/**` (except `server/`) or `hosts/abeeNix/**`: the abeeNix system build
   - `modules/nixos/server/**` or `hosts/<server>/**`: that server's build
   - `flake.nix` or `pkgs/**`: all of the above that use it
   - Darwin-only files: you can't build them here, so say they are unverified.

Report what you actually ran. If a build wasn't run, say so.

## Architecture
- `flake.nix` defines `mkNixosConfiguration`, `mkDarwinConfiguration` and `mkHomeConfiguration`. Each one loads `./hosts/<hostname>` or `./home/<username>/<hostname>` and passes these via `specialArgs`/`extraSpecialArgs`: `inputs`, `outputs`, `hostname`, `username`, `themeFolder` (`./theming`), and a module-root path (`nixosModules`, `darwinModules`, or `hmModules`).
- Modules import each other through those root paths (for example `"${hmModules}/profiles/dev.nix"` or `"${nixosModules}/programs/steam"`). Inside `modules/home-manager/profiles/`, the convention is relative paths such as `../terminal/<name>`.
- **Home Manager is standalone** (`homeConfigurations."abee@abeeNix"`). It is not a NixOS module, so NixOS and Home Manager configs are built and switched separately.
- **System side (desktop):** `hosts/abeeNix/default.nix` imports `modules/nixos/profiles/desktop.nix`, which imports `profiles/base.nix`. It also imports individual modules from `modules/nixos/{desktop,programs,services}/<name>/default.nix`.
- **System side (servers):** each `hosts/<server>/default.nix` imports `proxmox-lxc.nix` and `modules/nixos/server`. (`modules/nixos/profiles/server.nix` exists but no host imports it.)
- **User side:** `home/abee/<host>/default.nix` imports profiles from `modules/home-manager/profiles/` (`base`, `desktop`, `dev`, `gaming`, `media`, `onepassword`) and desktop modules. Each profile imports the modules for its topic and adds `home.packages`.
- Large desktop modules (`desktop/umbriel`, `desktop/noctalia-shell`) are split into one file per concern (keybinds, window rules, bar, plugins, …). `default.nix` imports the others.
- **Secrets:** sops-nix with age. `.sops.yaml` gives one secrets file per server (`secrets/<host>.yaml`), encrypted to the user key plus the host key. Hosts read them through `sops.secrets.*` and `sops.templates` (see `hosts/glance`). To get a new host's age key: `ssh-keyscan <IP> | ssh-to-age`.
- **Custom packages:** `pkgs/<name>/default.nix` (a flat layout, but the package contents follow nixpkgs by-name conventions). Expose each one through the flake's `packages` output, with its source as a `flake = false` input (see `ani2xcur`).
- `hosts/glance` builds Glance dashboard pages from `hosts/glance/pages/` and passes shared args to them (`jellyfin` and `kavita` URLs).

## Conventions
- **Home Manager modules** live at `modules/home-manager/<category>/<name>/default.nix`. They have **no custom options and no `mkEnableOption`**. A module is turned on by importing it from a profile.
- **NixOS modules** follow the same rule: `modules/nixos/<category>/<name>/default.nix`, no custom options, turned on by importing it from a host (or from a profile).
- **Platform checks:** use `pkgs.stdenv.hostPlatform.isDarwin` / `isLinux` (see `terminal/ssh`). `profiles/base.nix` is meant to be shared with Darwin, so guard anything Linux-only that it pulls in with `lib.mkIf pkgs.stdenv.hostPlatform.isLinux`. That includes Linux-only packages and Wayland-specific settings.
- Prefer Home Manager `programs.<name>` / `services.<name>` options over `home.packages` + `xdg.configFile`.
- A module that sets options from an upstream module imports that module itself (for example `terminal/nvim` imports `inputs.nvf.homeModules.default`). Don't rely on some other module having imported it.
- Use `username` / `config.home.homeDirectory` instead of hardcoding `abee` or `/home/abee` in shared modules.
- Shared code goes in `modules/`. Host-specific code goes in `hosts/<name>/` or `home/abee/<host>/`.
- Keep NixOS-only and Darwin-only options separate. Check an option exists on the target platform with the nixos MCP (`source: "darwin"` for nix-darwin).

## Rules
- Never touch `hardware-configuration.nix` or any `stateVersion`.
- **Secrets:** never read, decrypt or edit `secrets/*.yaml` or `.sops.yaml`. If a change needs a new secret, add the `sops.secrets.<name>` declaration in the host config, then ask the user to add the value with `sops ./secrets/<host>.yaml`.
- Don't bump inputs or add new flake inputs without asking.
- Don't enable new modules on hosts without being asked.
- Don't leave this folder unless clearly asked to.
- Before a non-trivial change, find how nixpkgs or the upstream project does it and follow that shape.
- Update `README.md` (following "Writing the README" below) when you add, remove, or move a module, a host, or a profile, or when you change the desktop, shell, or file manager.

## Adding an application
Adding an app does **not** automatically mean creating a module. Go through these in order and stop at the first match:
1. Use the nixos MCP to search Home Manager options for `programs.<name>` and `services.<name>`. Don't guess from memory.
2. If an option exists, create a module:
   - Pick a category: `terminal/` (CLI and shell), `programs/` (GUI), `services/` (user services and timers), `desktop/` (compositor and shell), `theming/`.
   - Create `<category>/<name>/default.nix`, copying the shape of a sibling (for example `terminal/ssh`, `programs/kitty`).
   - Import it from the matching profile (`base.nix` means everywhere, including Darwin). If no profile fits, ask before importing it from a host or home file.
3. If no option exists, add `pkgs.<name>` to `home.packages` in the best-fitting profile (`desktop.nix` for GUI apps, `dev.nix` for dev tools, …). That's one line and no new file.
4. Only create a package in `pkgs/` if the app isn't in nixpkgs at all.

The same order applies to system-level apps: check NixOS `programs.<name>` / `services.<name>` first, and only then use `environment.systemPackages`. Then run the Verification steps above.

Report which path you took and why (for example "no programs.foo option, added to desktop.nix").

## Writing the README
- State the active desktop, file manager, and shell.
- Explain the project layout for a reader who is fairly new to Nix and NixOS.
- Don't document options or hosts that don't exist. Check against the repo.
- Keep it under about 60 lines. Link to directories instead of listing modules. The current README still lists modules, so restructure it the next time you edit it.
