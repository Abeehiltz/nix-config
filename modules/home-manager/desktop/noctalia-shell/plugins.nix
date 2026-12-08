{ lib, pkgs, ... }:
let
  # The W Engine plugin gives Noctalia the Workshop preview as the still for
  # scene wallpapers. Those previews are small squares, so the lockscreen shows
  # a zoomed-in crop. This wrapper asks the renderer for a screenshot of what it
  # actually draws on the output and sets that as the Noctalia wallpaper.
  linux-wallpaperengine = pkgs.writeShellApplication {
    name = "linux-wallpaperengine";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      real=${lib.getExe pkgs.linux-wallpaperengine}

      output=""
      bg=""
      has_screenshot=0
      prev=""
      for arg in "$@"; do
        case "$prev" in
          --screen-root) output=$arg ;;
          --bg) bg=$arg ;;
        esac
        if [ "$arg" = --screenshot ]; then
          has_screenshot=1
        fi
        prev=$arg
      done

      # Anything that is not a plain "wallpaper on an output" launch runs as is.
      if [ -z "$output" ] || [ -z "$bg" ] || [ "$has_screenshot" = 1 ] ||
        ! command -v noctalia >/dev/null; then
        exec "$real" "$@"
      fi

      dir=''${XDG_CACHE_HOME:-$HOME/.cache}/w-engine-stills
      mkdir -p "$dir"
      name=$output-$(basename "$bg")
      still=$dir/$name.png
      pending=$dir/.$name.png
      rm -f "$pending"

      # After the exec below, $$ is the renderer. Wait for its screenshot, then
      # hand it to Noctalia. Give up if the renderer is stopped first, so a
      # wallpaper that was already replaced cannot overwrite the newer still.
      (
        for _ in $(seq 60); do
          sleep 0.5
          kill -0 $$ 2>/dev/null || exit 0
          if [ -s "$pending" ]; then
            break
          fi
        done
        [ -s "$pending" ] || exit 0
        # Let the file finish writing and the plugin's own still land first.
        sleep 1
        kill -0 $$ 2>/dev/null || exit 0
        mv -f "$pending" "$still"
        noctalia msg wallpaper-set "$output" "$still"
      ) >/dev/null 2>&1 &

      # The delay is in frames: long enough for scenes that fade in.
      exec "$real" "$@" --screenshot "$pending" --screenshot-delay 120
    '';
  };
in
{
  programs.noctalia.settings.plugins = {

    enabled = [
      "barrulus/umbriel-shaders"
      # Wallpaper Engine wallpapers from the Steam Workshop. Needs Wallpaper
      # Engine installed through Steam. Its colour sync stays on: it sets a
      # still of the live wallpaper as the Noctalia wallpaper, which is what
      # the lockscreen shows. The palette itself stays with Stylix.
      "tadomika_ari/w-engine"
    ];
  };

  # Renderer the W Engine plugin starts and stops, wrapped (see above). The
  # Home Manager `services.linux-wallpaperengine` module is not used because it
  # would run its own fixed wallpaper next to the plugin's.
  home.packages = [ linux-wallpaperengine ];
}
