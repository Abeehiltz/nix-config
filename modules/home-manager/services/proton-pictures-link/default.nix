{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Replaces each Proton prefix's Pictures folder with a link to the user's
  # Pictures folder, so in-game screenshots land outside the prefix.
  linkScript = pkgs.writeShellScript "proton-pictures-link" ''
    set -eu
    export PATH=${
      lib.makeBinPath [
        pkgs.coreutils
        pkgs.findutils
        pkgs.gnused
        pkgs.rsync
      ]
    }

    steam="$HOME/.local/share/Steam"
    target=${lib.escapeShellArg config.xdg.userDirs.pictures}
    vdf="$steam/steamapps/libraryfolders.vdf"

    libraries() {
      echo "$steam"
      if [ -f "$vdf" ]; then
        sed -n 's/^[[:space:]]*"path"[[:space:]]*"\(.*\)"[[:space:]]*$/\1/p' "$vdf"
      fi
    }

    pending=0
    link_all() {
      pending=0
      while IFS= read -r library; do
        for app in "$library"/steamapps/compatdata/*/; do
          [ -d "$app" ] || continue
          user="''${app}pfx/drive_c/users/steamuser"

          if [ ! -d "$user" ]; then
            # Proton has not filled this prefix yet. Only wait for recent ones.
            if [ -n "$(find "$app" -maxdepth 0 -mmin -10)" ]; then
              pending=1
            fi
            continue
          fi

          pics="$user/Pictures"
          [ -L "$pics" ] && continue

          if [ -d "$pics" ]; then
            # Move what is there, never overwriting. Files that could not be
            # moved stay in place and block the link.
            rsync -rlt --omit-dir-times --ignore-existing --remove-source-files \
              "$pics/" "$target/"
            find "$pics" -depth -type d -empty -delete
          fi

          if [ -e "$pics" ]; then
            echo "warning: $pics still has files that already exist in $target, not linking" >&2
            continue
          fi

          ln -s "$target" "$pics"
          echo "linked $pics"
        done
      done < <(libraries | sort -u)
    }

    mkdir -p "$target"

    # The path unit fires as soon as Steam creates compatdata/<appid>, before
    # Proton has created the user folders. Retry for a few minutes at most.
    for _ in $(seq 10); do
      link_all
      [ "$pending" = 1 ] || break
      sleep 30
    done
  '';
in
{
  systemd.user.services.proton-pictures-link = {
    Unit.Description = "Link Proton prefix Pictures folders to the user Pictures folder";
    Service = {
      Type = "oneshot";
      ExecStart = "${linkScript}";
      TimeoutStartSec = "10m";
      Nice = 19;
      IOSchedulingClass = "idle";
    };
    # Run once per login. This also repairs links undone by a Proton upgrade.
    Install.WantedBy = [ "default.target" ];
  };

  # Run again when Steam creates a prefix for a new game.
  systemd.user.paths.proton-pictures-link = {
    Unit.Description = "Watch for new Proton prefixes";
    Path.PathChanged = "%h/.local/share/Steam/steamapps/compatdata";
    Install.WantedBy = [ "paths.target" ];
  };
}
