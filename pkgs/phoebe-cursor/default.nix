{
  lib,
  stdenvNoCC,
  requireFile,
  unzip,
  ani2xcur,
}:
stdenvNoCC.mkDerivation {
  pname = "phoebe-cursor";
  version = "0-unstable-2025-03-02";

  # The artist forbids redistribution, so the archive is not fetched or kept
  # in this repo. It has to be added to the Nix store by hand.
  src = requireFile {
    name = "phoebe_cursor.zip";
    hash = "sha256-NvzrTJ63rR87jBtxwNXOl6w4Gu75ni6h13vm2o7qur8=";
    message = ''
      The Phoebe cursor by BLZ can't be redistributed. Get phoebe_cursor.zip
      from the artist (https://ko-fi.com/blz_404) and add it to the store:

        nix-store --add-fixed sha256 ./phoebe_cursor.zip
    '';
  };

  nativeBuildInputs = [
    unzip
    ani2xcur
  ];

  # The archive holds one zip per platform; only the Windows one has the
  # .ani files that ani2xcur converts.
  unpackPhase = ''
    runHook preUnpack
    unzip -q $src "WindowsPhoebe- BLZ.zip"
    unzip -q "WindowsPhoebe- BLZ.zip" "Cursors/*"
    cd Cursors
    runHook postUnpack
  '';

  buildPhase = ''
    runHook preBuild
    cp ${./Cursor.toml} Cursor.toml
    ani2xcur build
    runHook postBuild
  '';

  # ani2xcur writes aliases as absolute symlinks into the build directory, so
  # point them at their sibling file instead.
  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/icons
    cp -a theme $out/share/icons/Phoebe
    for link in $out/share/icons/Phoebe/cursors/*; do
      if [ -L "$link" ]; then
        ln -sfn "$(basename "$(readlink "$link")")" "$link"
      fi
    done
    runHook postInstall
  '';

  meta = {
    description = "Phoebe animated cursor theme by BLZ, converted to Xcursor";
    homepage = "https://ko-fi.com/blz_404";
    license = lib.licenses.unfree;
    platforms = lib.platforms.linux;
  };
}
