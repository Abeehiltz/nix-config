# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  inputs,
  hostname,
  nixosModules,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    "${nixosModules}/profiles/desktop.nix"
    "${nixosModules}/desktop/niri"
    "${nixosModules}/desktop/umbriel"
    "${nixosModules}/programs/steam"
    "${nixosModules}/programs/1password"
    "${nixosModules}/programs/lact"
    "${nixosModules}/programs/skwd-wall"
    "${nixosModules}/programs/xivlauncher-rb"
    "${nixosModules}/services/sunshine"
    #"${nixosModules}/services/llama-cpp"

    # Hardware includes
    inputs.nixos-hardware.nixosModules.common-gpu-amd
    inputs.nixos-hardware.nixosModules.common-pc-ssd
    inputs.nixos-hardware.nixosModules.common-cpu-intel
  ];

  networking.hostName = hostname; # Define your hostname.

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
}
