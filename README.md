# nix-config
My nix config

## Screenshots
![desktop screenshot with kitty terminal using fastfetch](./theming/screenshot1.png?raw=true)

## Programs used
Shell: fish
Terminal: kitty + Starship
WM: Umbriel
File manager: Luciole (Noctalia)

## Overview
This Nix configuration manages both NixOS (abeeNix) and nix-darwin (BabeeMac) systems using Home Manager.
It also manages all my containers and VM with NixOS on Proxmox.

### Hosts
- **abeeNix**: NixOS system with Umbriel desktop environment
- **BabeeMac**: nix-darwin system (not actively configured in this repo)
- **glance**: NixOS LXC container with the Glance dashboard application deployed in Proxmox.
- **dmz-reverse-proxy**: NixOS LXC container running the reverse proxy, deployed in Proxmox.

### Layout
Each module is one folder with a `default.nix`. A module is turned on by importing it.
- [hosts/](./hosts): system config, one folder per host
- [home/abee/](./home/abee): Home Manager (user) config, one folder per host
- [modules/nixos/](./modules/nixos): system modules (`desktop`, `programs`, `services`, `server`, `profiles`)
- [modules/home-manager/](./modules/home-manager): user modules (`desktop`, `programs`, `services`, `terminal`, `theming`)
- [modules/home-manager/profiles/](./modules/home-manager/profiles): groups of user modules by topic (base, desktop, dev, gaming, media, onepassword)
- [modules/darwin/](./modules/darwin): nix-darwin modules
- [pkgs/](./pkgs): custom packages
- [theming/](./theming): theme assets and README screenshots
- [secrets/](./secrets): sops-nix encrypted secrets, one file per server

## Commands to remember:
### Before the first Home Manager build
The [Phoebe cursor](./pkgs/phoebe-cursor) can't be redistributed, so its archive is not in this repo.
Get `phoebe_cursor.zip` from the artist and add it to the Nix store, or the build fails:
```bash
nix-store --add-fixed sha256 ./phoebe_cursor.zip
```

### For desktop
```bash
# Update flakes 
sudo nix flake update --flake ~/nix-config/

# Rebuild nixos config: 
sudo nixos-rebuild switch --flake ~/nix-config/

# home-manager config: 
home-manager switch --flake ~/nix-config
```

### For Servers
```bash
# For first configuration, before username is created.
## If using secrets, run and get the age1 key to add to .sops.yaml
ssh-keyscan <IP> 2>/dev/null | ssh-to-age 

nixos-rebuild test --flake .#glance --target-host root@<container-ip> --build-host localhost
nixos-rebuild switch --flake .#glance --target-host root@<container-ip> --build-host localhost

# Afterwards
nixos-rebuild switch --flake .#glance --target-host abee@<container-ip> --build-host localhost --sudo
```

## Inspirations
https://github.com/AlexNabokikh/nix-config for how to setup a modular nixos repository
https://github.com/0thElement/nixconf for inspiration for AGS integration
