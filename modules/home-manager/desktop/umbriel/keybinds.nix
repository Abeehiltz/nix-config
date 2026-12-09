{
  programs.umbriel.settings.keybinds = {
    # Noctalia commands
    "Mod+Space" = "spawn noctalia msg panel-toggle launcher";
    "Mod+V" = "spawn noctalia msg panel-toggle clipboard";
    "Mod+L" = "spawn noctalia msg session lock";

    # Media, volume and brightness keys from any input device, routed through the
    # Noctalia shell so its OSDs show. Safe while the session is locked.
    # https://docs.noctalia.dev/noctalia/compositor-settings/umbriel
    "XF86AudioRaiseVolume" = {
      action = "spawn noctalia msg volume-up";
      allow_when_locked = true;
    };
    "XF86AudioLowerVolume" = {
      action = "spawn noctalia msg volume-down";
      allow_when_locked = true;
    };
    "XF86AudioMute" = {
      action = "spawn noctalia msg volume-mute";
      allow_when_locked = true;
      repeat = false;
    };
    "XF86AudioPlay" = {
      action = "spawn noctalia msg media toggle";
      allow_when_locked = true;
      repeat = false;
    };
    "XF86AudioNext" = {
      action = "spawn noctalia msg media next";
      allow_when_locked = true;
    };
    "XF86AudioPrev" = {
      action = "spawn noctalia msg media previous";
      allow_when_locked = true;
    };
    "XF86MonBrightnessUp" = {
      action = "spawn noctalia msg brightness-up";
      allow_when_locked = true;
    };
    "XF86MonBrightnessDown" = {
      action = "spawn noctalia msg brightness-down";
      allow_when_locked = true;
    };

    # Opening programs
    "Mod+T" = {
      action = "spawn kitty";
      repeat = false;
    };

    # Wallpaper Engine picker (W Engine plugin for Noctalia)
    "Mod+Shift+W" = {
      action = "spawn noctalia msg panel-toggle tadomika_ari/w-engine:w-engine-panel";
      repeat = false;
    };

    # Open Overview
    "Mod+O" = {
      action = "overview-toggle";
      repeat = false;
    };

    # Windows commands
    "Mod+Q" = {
      action = "window-close";
      repeat = false;
    };
    "Mod+Escape" = "window-kill";
    "Mod+C" = {
      action = "window-toggle-floating";
      repeat = false;
    };
    "Mod+Shift+C" = {
      action = "window-focus-switch-floating";
      repeat = false;
    };
    "Mod+P" = {
      action = "window-toggle-pinned";
      repeat = false;
    };
    "Mod+M" = {
      action = "window-toggle-maximize-to-edges";
      repeat = false;
    };
    "Mod+F11" = {
      action = "window-toggle-fullscreen";
      repeat = false;
    };
    "Mod+R" = "window-cycle-primary-extent";
    "Mod+Shift+R" = "window-cycle-secondary-extent";
    "Mod+Ctrl+R" = "window-cycle-primary-extent-back";
    "Mod+Minus" = "window-modify-primary-extent -0.02";
    "Mod+Equal" = "window-modify-primary-extent +0.02";
    "Mod+Shift+Minus" = "window-modify-secondary-extent -0.02";
    "Mod+Shift+Equal" = "window-modify-secondary-extent +0.02";
    "Mod+F" = "window-set-primary-extent 1.0";
    "Mod+Shift+F" = "window-set-secondary-extent 1.0";
    "Mod+H" = "window-set-primary-extent 0.5";
    "Mod+Shift+H" = "window-set-secondary-extent 0.5";
    "Mod+Comma" = "window-consume-or-expel-left";
    "Mod+Period" = "window-consume-or-expel-right";
    "Mod+Ctrl+Comma" = "window-consume-from-left";
    "Mod+Ctrl+Period" = "window-consume-from-right";
    "Mod+W" = {
      action = "column-toggle-tabbed";
      repeat = false;
    };
    "Mod+Alt+Right" = "column-focus-tab-next";
    "Mod+Alt+Left" = "column-focus-tab-previous";
    "Mod+WheelUp" = "window-focus-left";
    "Mod+WheelDown" = "window-focus-right";

    # Focus and movement
    "Mod+Left" = "window-focus-or-output-left";
    "Mod+Down" = "window-focus-or-workspace-down";
    "Mod+Up" = "window-focus-or-workspace-up";
    "Mod+Right" = "window-focus-or-output-right";
    # "Mod+H" = "window-focus-left";
    # "Mod+J" = "window-focus-down";
    # "Mod+K" = "window-focus-up";
    # "Mod+L" = "window-focus-right";
    "Mod+F1" = "window-focus-next";
    "Mod+Shift+Left" = "window-move-or-output-left";
    "Mod+Shift+Down" = "window-move-or-workspace-down";
    "Mod+Shift+Up" = "window-move-or-workspace-up";
    "Mod+Shift+Right" = "window-move-or-output-right";
    "Mod+Ctrl+Left" = "output-focus-left";
    "Mod+Ctrl+Right" = "output-focus-right";
    "Mod+Ctrl+Shift+Left" = "window-move-to-output-left";
    "Mod+Ctrl+Shift+Right" = "window-move-to-output-right";
    "Mod+Tab" = "window-focus-last";

    "Alt+Tab" = "spawn noctalia msg window-switcher hold";

    # Workspaces
    # Move the whole workspace, retaining its name, layout, and windows.
    # "Mod+Ctrl+Page_Down" = "workspace-move-to-output-next"
    # "Mod+Ctrl+Page_Up" = "workspace-move-to-output-previous"
    # "Mod+Ctrl+W" = "workspace-move-to-output current WEB --output DP-1"
    "Mod+1" = "workspace-switch --index 1";
    "Mod+2" = "workspace-switch --index 2";
    "Mod+3" = "workspace-switch --index 3";
    "Mod+4" = "workspace-switch --index 4";
    "Mod+5" = "workspace-switch --index 5";
    "Mod+6" = "workspace-switch --index 6";
    "Mod+7" = "workspace-switch --index 7";
    "Mod+8" = "workspace-switch --index 8";
    "Mod+9" = "workspace-switch --index 9";
    "Mod+Shift+1" = "window-move-to-workspace --index 1";
    "Mod+Shift+2" = "window-move-to-workspace --index 2";
    "Mod+Shift+3" = "window-move-to-workspace --index 3";
    "Mod+Shift+4" = "window-move-to-workspace --index 4";
    "Mod+Shift+5" = "window-move-to-workspace --index 5";
    "Mod+Shift+6" = "window-move-to-workspace --index 6";
    "Mod+Shift+7" = "window-move-to-workspace --index 7";
    "Mod+Shift+8" = "window-move-to-workspace --index 8";
    "Mod+Shift+9" = "window-move-to-workspace --index 9";

    # Scratchpad
    "Mod+Shift+X" = {
      action = "window-move-to-scratchpad";
      repeat = false;
    };
    "Mod+X" = "scratchpad-toggle";
    "Mod+Ctrl+X" = {
      action = "window-restore-from-scratchpad";
      repeat = false;
    };

    # Screenshot settings
    "Mod+Shift+S" = "spawn noctalia msg screenshot-region";

    # Show cheatsheet
    "Mod+Slash" = "cheatsheet-toggle";

    # 1password
    "Ctrl+Shift+Space" = "spawn 1password --quick-access";
  };
}
