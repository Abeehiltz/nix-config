{ pkgs, ... }:
let
  # Discord from nixpkgs PR #596428 (merged 2026-12-02), which fixes the
  # updater patch for the new Discord updater. Remove this pin once the flake's
  # nixpkgs input includes the merge commit.
  discordFixed =
    (import
      (fetchTarball {
        url = "https://github.com/NixOS/nixpkgs/archive/7bdf9f80aae7d213a657a1ff4601c12a9c57a143.tar.gz";
        sha256 = "1fwmagj5yqci3fnbhfjng64s5b7wnjpc2ifvy1jxb1zid8bp49f0";
      })
      {
        inherit (pkgs.stdenv.hostPlatform) system;
        config.allowUnfree = true;
      }
    ).discord;
in
{
  programs.discord = {
    enable = true;
    package = discordFixed;
  };
}
