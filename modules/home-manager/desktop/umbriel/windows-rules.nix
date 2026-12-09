{
  programs.umbriel.settings.window_rule = [
    {
      blur = true;
      blur_ignore_alpha = 0.6;
      blur_optimized = true;
    }
    # maximise by default if alone
    {
      match.is_alone = true;
      default_maximize = true;
    }
    {
      match.app_id = "^dev.noctalia.Noctalia$";
      default_floating = true;
      default_floating_size = {
        width = 0.5;
        height = 0.5;
      };
    }

    # ----- #
    # STEAM #
    # ----- #
    {
      match = {
        app_id = "steam";
        title = ''^notificationtoasts_\d+_desktop$'';
      };
      default_focused = false;
      default_position = {
        x = 10;
        y = 10;
        anchor = "bottom_right";
      };
    }
    # Steam's windows share one CEF GPU process. Umbriel sends a hidden X11
    # window a frame callback only every 100 ms, so the Steam client sitting on
    # another workspace stalls the in-game overlay. Keep it drawing at full rate.
    {
      match.app_id = "^steam$";
      background_render = true;
    }
    # Game opening weird new windows, now open as floating windows instead.
    {
      match = {
        app_id = "^steam_app_.*$";
        title = "Form";
      };

      default_focused = false;
    }
    {
      match = {
        app_id = "steam.*";
      };
      default_workspace = "steam";
    }
    {
      match = {
        app_id = "steam";
        title = "Steam Big Picture Mode";
      };

      default_focused = true;
      default_fullscreen = true;
      default_workspace = "steam";
    }
    # Steam Big Picture streamed through Sunshine. default_output is ignored
    # when the "sunshine" virtual output does not exist, so local use is unchanged.
    {
      match = {
        app_id = "^steam$";
        title = "[Bb]ig [Pp]icture";
      };
      default_output = "sunshine";
      default_fullscreen = true;
    }
    # Proton games streamed through Sunshine
    {
      match.app_id = "^steam_app_";
      default_output = "sunshine";
    }
    # Discord
    {
      match = {
        app_id = "vesktop";
      };
      default_workspace = "discord";
      default_maximize = true;
    }
    # Picture in Picture
    {
      match.title = "Picture-in-Picture";
      default_floating = true;
      default_floating_size = {
        width = 0.33;
        height = 0.33;
      };
      default_position = {
        x = 10;
        y = 10;
        anchor = "top_right";
      };
    }
  ];

  programs.umbriel.settings.layer_rule = [
    {
      match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$";
      blur = true;
      blur_ignore_alpha = 0.6;
      blur_optimized = false;
    }
  ];
}
