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

  environment.systemPackages = with pkgs; [
    kitty
    wl-clipboard
    xwayland
  ];
}
