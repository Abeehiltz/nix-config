---
name: add-app
description: Use when the user asks to add, install, or set up an application, program, service, or package in this Nix config. Decides whether it needs a Home Manager or NixOS module, a one-line home.packages entry, or a custom pkgs/ package.
---

# Adding an application

Adding an app does **not** automatically mean creating a module. Go through these steps in order and stop at the first match.

1. **Check for a Home Manager or NixOS option.** Use the nixos MCP (`nix` tool) to search for `programs.<name>` and `services.<name>`. For Home Manager, use `source: "home-manager"`. For NixOS, search the NixOS options. Do not guess from memory.

2. **If an option exists, create a module.**
   - Pick a category:
     - `terminal/`: CLI and shell tools
     - `programs/`: GUI apps
     - `services/`: user services and timers
     - `desktop/`: compositor and shell
     - `theming/`
   - Create `modules/home-manager/<category>/<name>/default.nix` (or `modules/nixos/<category>/<name>/default.nix` for system-level apps). Copy the shape of a sibling, such as `terminal/ssh` or `programs/kitty`.
   - Follow the module rules: no custom options and no `mkEnableOption`. Use `pkgs.stdenv.hostPlatform.isLinux` / `isDarwin` guards where needed. Use `username` / `config.home.homeDirectory` instead of hardcoding paths.
   - Import it from the matching profile in `modules/home-manager/profiles/` (`base.nix` means everywhere, including Darwin). If no profile fits, ask the user before importing it from a host or home file.

3. **If no option exists, add the package to `home.packages`.** Put `pkgs.<name>` in the best-fitting profile: `desktop.nix` for GUI apps, `dev.nix` for dev tools, and so on. This is one line and no new file. For system-level apps, use `environment.systemPackages` instead.

4. **Only create a package in `pkgs/` if the app isn't in nixpkgs at all.**
   - Create `pkgs/<name>/default.nix`, following nixpkgs by-name conventions.
   - Expose it through the flake's `packages` output.
   - Its source goes in as a `flake = false` input (see `ani2xcur`).
   - Adding a flake input needs the user's approval first.

## Afterwards

- Report which path you took and why, for example: "no `programs.foo` option, added to `desktop.nix`".
- Don't enable a new module on a host unless the user asked for it.
- Run the `nix-verify` skill on the edited files.
- If the change touches the README's module, host or profile list, run the `readme-update` skill.
