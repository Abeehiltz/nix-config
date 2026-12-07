{ pkgs, ... }: {
  imports = [
    ../services/proton-pictures-link
  ];

  home.packages = with pkgs; [
    lutris
    sgdboop
    vintagestory
  ];
}
