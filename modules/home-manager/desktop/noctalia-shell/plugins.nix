{
  programs.noctalia.settings.plugins = {

    enabled = [
      "barrulus/umbriel-shaders"
      "noctalia/mpvpaper"
    ];
  };

  programs.noctalia.settings.plugin_settings = {
    "noctalia/mpvpaper".video_directory = "~/Videos/Wallpapers";
  };
}
