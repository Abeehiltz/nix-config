{ inputs, pkgs, ... }:
{
  imports = [
    ./bar.nix
    ./control-center.nix
    ./desktop.nix
    ./dock.nix
    ./lockscreen.nix
    ./notifications.nix
    ./services.nix
    #    ./theming.nix
    ./plugins.nix
    ./shell.nix
  ];

  programs.noctalia = {
    enable = true;
    # Build from the flake input, not nixpkgs, so the shell stays in step with
    # Umbriel, which also comes from its flake input.
    package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };
}
