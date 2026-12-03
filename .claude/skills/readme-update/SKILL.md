---
name: readme-update
description: Use when writing or editing README.md, or when a change adds, removes or moves a module, host, or profile, or changes the desktop, shell, or file manager. Gives the README rules for this repo.
---

# Updating the README

Update `README.md` when you:
- add, remove, or move a module, host, or profile, or
- change the desktop, shell, or file manager.

## What the README must do

- State the active desktop, file manager, and shell.
- Explain the project layout for a reader who is fairly new to Nix and NixOS.
- Describe only options and hosts that exist. Check against the repo before writing a name.
- Stay under about 60 lines.
- Link to directories instead of listing individual modules.

## Known problem

The current README still lists modules. When you edit it, restructure it to link to directories instead of listing modules, and keep it under about 60 lines.

## Checks before finishing

- Every host, profile, and desktop named in the README exists in the repo.
- The line count is under about 60.
- Report what you changed and which items you checked.
