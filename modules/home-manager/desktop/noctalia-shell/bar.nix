{ pkgs, lib, ... }:

let
  tvMode = pkgs.writeShellScriptBin "tv-mode" ''
    export PATH=${
      lib.makeBinPath [
        pkgs.pulseaudio # pactl
        pkgs.gawk
        pkgs.gnugrep
        pkgs.coreutils
        pkgs.util-linux # flock
        pkgs.libnotify # notify-send
      ]
    }:$PATH

    TV="HDMI-A-1"
    OLED="DP-1"
    CARD="alsa_card.pci-0000_03_00.1"
    TV_PROFILE="output:hdmi-stereo-extra3"
    DESK_PROFILE="output:hdmi-stereo"
    DESK_SINK="alsa_output.usb-Burr-Brown_from_TI_USB_Audio_CODEC-00.analog-stereo-output"

    # A second click while running leaves Big Picture; the first copy then cleans up.
    exec 9>"$XDG_RUNTIME_DIR/tv-mode.lock"
    if ! flock -n 9; then
      steam steam://close/bigpicture
      exit 0
    fi

    enabled() {
      umbriel outputs | awk -v o="$1" '$1==o{f=1;next} /^[^ ]/{f=0} f&&/Enabled:/{print $2}' | grep -q yes
    }

    restore() {
      umbriel msg dpms-on "$OLED"
      umbriel msg dpms-off "$TV"
      pactl set-card-profile "$CARD" "$DESK_PROFILE"
      pactl set-default-sink "$DESK_SINK"
    }
    trap restore EXIT

    # 1. bring up the TV
    umbriel msg dpms-on "$TV" 
    for i in $(seq 20); do enabled "$TV" && break; sleep 0.5; done
    if ! enabled "$TV"; then
      notify-send "tv-mode" "TV output didn't come up. Is the Denon on the right input?"
      exit 1
    fi
    sleep 1

    # 2. only now turn off the OLED
    umbriel msg dpms-off "$OLED"

    # 3. audio: switch the card to the Denon's profile, then use the sink it creates
    pactl set-card-profile "$CARD" "$TV_PROFILE"
    sleep 1
    TV_SINK=$(pactl list short sinks | awk '/pci-0000_03_00.1/ {print $2; exit}')
    if [ -n "$TV_SINK" ]; then
      pactl set-default-sink "$TV_SINK"
      pactl set-sink-mute "$TV_SINK" 0
      pactl set-sink-volume "$TV_SINK" 100%
    else
      notify-send "tv-mode" "No HDMI sink for the Denon profile"
    fi

    # 4. launch Big Picture, wait for its window, then send its workspace to the TV
    steam steam://open/bigpicture
    for i in $(seq 60); do
      umbriel windows | grep -q "Steam Big Picture Mode" && break
      sleep 0.5
    done
    umbriel msg workspace-move-to-output "$TV" steam \
      || notify-send "tv-mode" "Couldn't move the steam workspace to the TV"

    sleep 0.3
    BPM_ID=$(umbriel windows --json | jq -r '.[] | select(.title == "Steam Big Picture Mode") | .id' | head -n1)
    [ -n "$BPM_ID" ] && umbriel msg window-focus-warp "$BPM_ID"

    while umbriel windows | grep -q "Steam Big Picture Mode"; do sleep 2; done

  '';
in
{
  programs.noctalia.settings = {
    bar.main = {
      background_opacity = 0.75;
      border_width = 1;
      margin_edge = 5;
      margin_ends = 15;

      start = [
        "clock"
        "launcher"
        "spacer"
        "taskbar"
        "audio_visualizer"
      ];
      center = [ "workspaces" ];
      end = [
        "tray"
        "notifications"
        "volume"
        "tv-mode"
        "control-center"
        "session"
      ];

      actions.middle = "none";
    };

    widget.taskbar = {
      group_by_workspace = true;
      group_single_icon_per_app = true;
      hide_empty_workspaces = true;
    };

    widget.tv-mode = {
      type = "custom_button";
      glyph = "device-tv";
      tooltip = "Couch mode (TV + Big Picture)";
      actions.left = "exec ${tvMode}/bin/tv-mode";
    };
  };
}
