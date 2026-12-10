{
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.umbriel.nixosModules.default
  ];

  programs.umbriel.enable = true;

  # Binary cache for the umbriel, noctalia and luciole flake inputs. Those
  # inputs must not follow our nixpkgs, or the cached builds no longer match.
  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordless-sync-users = [ "abee" ];
    settings = {
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
        path = "${pkgs.bibata-cursors}/share/icons";
      };
    };
  };

  # greetd is Type=idle, so on a fast boot it can start before udev has
  # finished coldplugging. The greeter compositor then fails to take every
  # input device from logind and never retries, leaving no keyboard or mouse.
  # Wait for udev first (bounded; "-" so a timeout never blocks the greeter).
  systemd.services.greetd.serviceConfig.ExecStartPre = [
    "-${pkgs.systemd}/bin/udevadm settle --timeout=10"
  ];

  environment.systemPackages = with pkgs; [
    kitty
    wl-clipboard
    xwayland
  ];
}
