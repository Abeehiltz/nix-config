{
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ../terminal/k9s
    ../terminal/lazygit
  ];

  home.packages = with pkgs; [
    talosctl
    kompose
    kubectl
    kubernetes-helm
    ansible
    openvpn
    dnsutils
    openssl
    inetutils
    terraform
    nodejs

    #    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop
    mcp-nixos
  ];
  home.file.".pi/agent/mcp.json".text = builtins.toJSON {
    mcpServers.nixos = {
      command = lib.getExe pkgs.mcp-nixos;
      description = "Search NixOS packages, options, Home Manager and nix-darwin options";
    };
  };
}
