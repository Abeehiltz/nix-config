{
  config,
  pkgs,
  username,
  ...
}:
let
  # Creates a virtual output sized to the Moonlight client when a stream starts,
  # and moves stream windows back to a physical output when it ends.
  # Based on https://docs.noctalia.dev/umbriel/streaming/
  umbrielSunshineOutput = pkgs.writeShellApplication {
    name = "umbriel-sunshine-output";
    runtimeInputs = [
      config.programs.umbriel.package
      pkgs.jq
    ];
    text = ''
      name=sunshine

      case "''${1:-}" in
        create)
          umbriel output-destroy "$name" >/dev/null 2>&1 || true
          width="''${SUNSHINE_CLIENT_WIDTH:-1920}"
          height="''${SUNSHINE_CLIENT_HEIGHT:-1080}"
          fps="''${SUNSHINE_CLIENT_FPS:-60}"
          umbriel output-create "$name" "''${width}x''${height}@''${fps}"
          ;;
        remove)
          # Wait (up to ~5s) for stream windows to close before moving anything.
          for _ in $(seq 1 25); do
            count=$(umbriel windows --json \
              | jq '[.[] | select((.workspace // "") | startswith("sunshine:"))] | length')
            [ "$count" -eq 0 ] && break
            sleep 0.2
          done

          # Pick an active workspace on another output, preferring the focused one.
          target=$(umbriel workspaces --json \
            | jq -r --arg out "$name" \
              '[.[] | select(.active and .output != $out)] | sort_by(.focused | not) | .[0] | select(. != null) | "\(.index) \(.output)"' \
            2>/dev/null || true)
          read -r target_index target_output <<<"$target" || true

          # Move leftover stream windows off the virtual output so Umbriel does not
          # send them back when an output with the same name reappears.
          # A bare number is a workspace name, so select the target by position.
          if [ -n "$target_index" ] && [ -n "$target_output" ]; then
            umbriel windows --json \
              | jq -r --arg out "$name" \
                '.[] | select((.output // "") == $out) | .id' \
              | while read -r id; do
                  umbriel msg window-focus "$id" || true
                  umbriel msg window-move-to-workspace-silent \
                    --index "$target_index" --output "$target_output" || true
                done
          fi

          umbriel output-destroy "$name" >/dev/null 2>&1 || true
          ;;
        *)
          echo "usage: umbriel-sunshine-output create|remove" >&2
          exit 1
          ;;
      esac
    '';
  };
  outputScript = "${umbrielSunshineOutput}/bin/umbriel-sunshine-output";

  # Sunshine ends the stream when an app's command exits. `steam steam://open/bigpicture`
  # returns immediately, so this opens Big Picture and then blocks until its window is
  # gone. Closing Big Picture on the TV then stops the stream instead of showing the desktop.
  steamBigPictureSession = pkgs.writeShellApplication {
    name = "steam-big-picture-session";
    runtimeInputs = [
      config.programs.umbriel.package
      pkgs.jq
      pkgs.util-linux # setsid
    ];
    text = ''
      big_picture_open() {
        umbriel windows --json \
          | jq -e 'any(.[]; .app_id == "steam" and ((.title // "") | test("big picture"; "i")))' \
            >/dev/null
      }

      # Detach Steam from this process so ending the stream never kills Steam itself
      # (this command starts Steam if it is not already running).
      setsid -f steam steam://open/bigpicture >/dev/null 2>&1

      # Wait up to 60s for the Big Picture window to appear.
      for _ in $(seq 1 120); do
        big_picture_open && break
        sleep 0.5
      done

      # Keep the stream alive while Big Picture is open.
      while big_picture_open; do
        sleep 1
      done
    '';
  };
in
{
  services.sunshine = {
    enable = true;
    autoStart = true; # starts with your graphical session
    capSysAdmin = true; # needed for KMS capture on Wayland
    openFirewall = true; # opens the Sunshine/Moonlight TCP and UDP ports

    settings = {
      capture = "wlr"; # wlr-screencopy, which Umbriel supports
      output_name = "sunshine";
      global_prep_cmd = builtins.toJSON [
        {
          do = "${outputScript} create";
          undo = "${outputScript} remove";
        }
      ];
    };

    applications = {
      apps = [
        {
          name = "Steam Big Picture";
          cmd = "${steamBigPictureSession}/bin/steam-big-picture-session";
          # The command is meant to keep running, so never treat a quick exit as detached.
          auto-detach = "false";
          # Runs when the client disconnects while Big Picture is still open. Sunshine runs
          # this app undo before the global undo, so the virtual output is destroyed last.
          prep-cmd = [
            {
              do = "";
              undo = "steam steam://close/bigpicture";
            }
          ];
        }
      ];
    };
  };

  # Virtual controller support for Sunshine (Moonlight forwards gamepads through uinput).
  hardware.uinput.enable = true;
  users.users.${username}.extraGroups = [
    "input"
    "uinput"
  ];
}
