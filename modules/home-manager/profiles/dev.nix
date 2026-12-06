{
  lib,
  config,
  pkgs,
  inputs,
  self,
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
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop
    mcp-nixos
  ];

  programs.claude-code = {
    enable = true;
    package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;

    # Merge declared keys into ~/.claude/settings.json instead of replacing it,
    # so runtime keys like "theme" keep working.
    mutableSettings = true;

    settings = {
      attribution = {
        commit = "";
        pr = "";
      };
    };

    # Obsidian's official skills (obsidianmd/obsidian-skills). The marketplace
    # is the repo root; the "obsidian" plugin lives in a subdirectory, so it is
    # referenced by store path and only that subdirectory is linked.
    marketplaces.obsidian-skills = pkgs.fetchFromGitHub {
      owner = "obsidianmd";
      repo = "obsidian-skills";
      rev = "9c9560a870fd490b0e1a847f2c8401a50e2d931d";
      hash = "sha256-OBqGXILvtpMiwe7ErNVeY71j2FCO2mSwNomu0T+4ngU=";
    };

    plugins.obsidian = "${config.programs.claude-code.marketplaces.obsidian-skills}/plugins/obsidian";

    # Global personal skills, linked into ~/.claude/skills/<name>. Each value is
    # a directory containing SKILL.md (source: modules/home-manager/programs/claude-skills).
    skills.home-assistant-conventions = ../programs/claude-skills/home-assistant-conventions;

    # Secrets are decrypted by sops-nix into the runtime dir. The Nix store
    # is world-readable, so the wrappers below read them at runtime and the
    # values never land in the store.
    mcpServers = {
      nixos = {
        command = lib.getExe pkgs.mcp-nixos;
      };

      # Browser automation. The nixpkgs wrapper sets PLAYWRIGHT_BROWSERS_PATH to
      # its own bundled Chromium, so no browser download happens at runtime.
      # PLAYWRIGHT_MCP_HEADLESS=false forces a headed browser. Without it, Playwright
      # falls back to headless on Linux when DISPLAY is unset. Claude Desktop does not
      # pass DISPLAY to MCP child processes, so it is set here for the X0 socket.
      playwright = {
        command = lib.getExe pkgs.playwright-mcp;
        env = {
          PLAYWRIGHT_MCP_HEADLESS = "false";
          DISPLAY = ":0";
          # Snapshots and console logs go to the cache, not the repo working directory.
          PLAYWRIGHT_MCP_OUTPUT_DIR = "${config.xdg.cacheHome}/playwright-mcp";
        };
      };

      home-assistant = {
        command = lib.getExe (
          pkgs.writeShellScriptBin "home-assistant-mcp" ''
            # home_assistant_mcp_url holds the full mcp-remote URL (includes the token).
            exec ${pkgs.nodejs}/bin/npx -y mcp-remote "$(cat ${config.sops.secrets.home_assistant_mcp_url.path})" --allow-http
          ''
        );
      };

      # Donetick tasks. Streamable HTTP endpoint with a bearer token, bridged to
      # stdio via mcp-remote so Claude Code and Claude Desktop can both use it.
      donetick = {
        command = lib.getExe (
          pkgs.writeShellScriptBin "donetick-mcp" ''
            export DONETICK_TOKEN="$(cat ${config.sops.secrets.donetick_access_token.path})"
            exec ${pkgs.nodejs}/bin/npx -y mcp-remote https://tasks.abeehiltz.com/mcp --header "Authorization: Bearer ''${DONETICK_TOKEN}"
          ''
        );
      };

      # Blender Lab MCP server (stdio). It relays to the "MCP" add-on running in
      # Blender on localhost:9876 (defaults). Pinned to a commit of projects.blender.org.
      blender = {
        command = lib.getExe pkgs.uv;
        args = [
          "tool"
          "run"
          "--from"
          "git+https://projects.blender.org/lab/blender_mcp.git@dbbf836ad4b1025f14a2b3b504c43903f39e0b04#subdirectory=mcp"
          "blender-mcp"
        ];
      };

      paperless = {
        command = lib.getExe (
          pkgs.writeShellScriptBin "paperless-mcp" ''
            export PAPERLESS_API_KEY="$(cat ${config.sops.secrets.paperless_api_key.path})"
            exec ${pkgs.nodejs}/bin/npx -y @baruchiro/paperless-mcp@2.3.1
          ''
        );
        env = {
          PAPERLESS_URL = "https://documents.abeehiltz.com";
        };
      };
    };
  };
  home.file.".pi/agent/mcp.json".text = builtins.toJSON {
    mcpServers.nixos = {
      command = lib.getExe pkgs.mcp-nixos;
      description = "Search NixOS packages, options, Home Manager and nix-darwin options";
    };
  };

  # Claude Desktop reads MCP servers from its own claude_desktop_config.json,
  # which the app also writes runtime state into. Merge only the mcpServers key
  # from the same declaration Claude Code uses; all other keys are kept.
  # Linux only: on macOS Claude Desktop keeps its config under Application Support.
  home.activation.claudeDesktopMcpServers = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    let
      mcpJson = pkgs.writeText "claude-desktop-mcp.json" (
        builtins.toJSON { inherit (config.programs.claude-code) mcpServers; }
      );
    in
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      cfg="${config.xdg.configHome}/Claude/claude_desktop_config.json"
      run mkdir -p "$(dirname "$cfg")"
      [ -f "$cfg" ] || run sh -c "printf '{}' > \"$cfg\""
      tmp="$(mktemp)"
      if ${pkgs.jq}/bin/jq --slurpfile m ${mcpJson} '.mcpServers = $m[0].mcpServers' "$cfg" > "$tmp"; then
        run install -m 600 "$tmp" "$cfg"
      else
        echo "claudeDesktopMcpServers: could not merge $cfg, left unchanged" >&2
      fi
      rm -f "$tmp"
    ''
  );

  sops = {
    age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
    defaultSopsFile = "${self}/secrets/abeeNix.yaml";
    secrets = {
      paperless_api_key = { };
      home_assistant_mcp_url = { };
      donetick_access_token = { };
    };
  };
}
