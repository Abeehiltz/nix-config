{
  programs.noctalia.settings.control_center = {
    sidebar = "full";
    sidebar_section = "full";
    width = 900;

    calendar = { };

    shortcuts = [
      { type = "notification"; }
      { type = "dark_mode"; }
      { type = "nightlight"; }
      { type = "noctalia/mpvpaper:shortcut"; }
      { type = "system"; }
      { type = "barrulus/umbriel-shaders:open"; }
    ];
  };
}
