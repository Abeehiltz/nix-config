{ inputs, pkgs, ... }:
{
  imports = [ inputs.skwd-wall.nixosModules.default ];

  # Installs the skwd suite and runs skwd-walld as a user service.
  # Open the picker with `skwd-wall-v2`.
  services.skwd-deck = {
    enable = true;
    # SteamCMD backend for Wallpaper Engine Workshop items (set in the picker
    # under Settings > Steam, with a Steam Web API key). Listed here so it is
    # also on the skwd-walld service PATH. Log in once with
    # `steamcmd +login <user> +quit`.
    extraPackages = [ pkgs.steamcmd ];
  };

  # Video wallpapers default to NV12 dmabuf buffers. Umbriel's GLES2 renderer
  # advertises NV12 but fails to draw it (GL_INVALID_OPERATION on every frame),
  # which freezes the desktop. Keep videos on the XRGB path instead.
  systemd.user.services.skwd-walld.environment.SKWD_VK_HYBRID_NV12 = "0";
}
