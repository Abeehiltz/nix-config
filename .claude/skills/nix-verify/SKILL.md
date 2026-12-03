---
name: nix-verify
description: Use after editing any .nix file in this repo, or when the user asks to verify, build, check, or format a Nix change. Gives the required format, flake check and build steps for the touched paths.
---

# Verifying a Nix change

Run these steps after editing any `.nix` file. Do not run `switch`, `sudo`, deploys, or `nix flake update` (see CLAUDE.md).

1. **Track new files.** Run `git add` on any new file. Flakes only see tracked files.

2. **Format the files you edited.**
   - One file: `nix fmt ./path/to/file.nix`
   - Several files: `nix fmt ./a.nix ./b.nix`
   - Check without writing: add `--check` after `--`, as in `nix fmt -- --check ./path/to/file.nix`.
   - The formatter is nixfmt-rs.

3. **Run the flake check.** `nix flake check`. This does **not** evaluate `homeConfigurations` or `darwinConfigurations`, so it cannot replace the Home Manager build.

4. **Build every configuration the change touches.** Use this table:

   | Touched path | Build |
   |---|---|
   | `modules/home-manager/**`, `home/abee/abeeNix/**` | Home Manager: `nix build '.#homeConfigurations."abee@abeeNix".activationPackage'` |
   | `modules/nixos/**` (except `server/`), `hosts/abeeNix/**` | Desktop: `nixos-rebuild build --flake .#abeeNix` |
   | `modules/nixos/server/**`, `hosts/<server>/**` | That server: `nixos-rebuild build --flake .#glance` or `.#dmz-reverse-proxy` |
   | `flake.nix`, `pkgs/**` | Every build above that uses the file |
   | Darwin-only files | Cannot be built here. Say they are unverified. |

   Never build BabeeMac (darwin or home config) on abeeNix. It needs a Mac.

## Reporting

Report exactly what you ran, with the result. If a build was not run, say so and give the reason. Do not describe a change as verified unless the commands above passed.
