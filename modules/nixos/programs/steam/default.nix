{
  pkgs,
  inputs,
  ...
}:
{
  # Add gamescope
  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };

  # Steam gaming platform configuration
  programs.steam = {
    enable = true;
    #   package = pkgs.steamWithMillennium;
    # SteamVR's vrmonitor ships an old Qt 5 with only the xcb plugin. It aborts when
    # QT_QPA_PLATFORM is "wayland" and doesn't understand a "wayland;xcb" fallback list.
    package = pkgs.steam.override {
      extraEnv.QT_QPA_PLATFORM = "xcb";
    };
    protontricks.enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
      inputs.dw-proton.packages.${pkgs.stdenv.hostPlatform.system}.dw-proton
    ];

    extraPackages = with pkgs; [
      hidapi
    ];
    extest.enable = true; # fixed the cursor issue
  };
}
