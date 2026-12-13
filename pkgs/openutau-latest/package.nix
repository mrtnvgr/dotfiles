{
  lib,
  appimageTools,
  fetchurl,
  makeDesktopItem,
  nix-update-script,
}:

let
  pname = "openutau-latest";
  version = "0.1.577.17-alpha";

  src = fetchurl {
    url = "https://github.com/openutau/OpenUtau/releases/download/${version}/OpenUtau-linux-x64.AppImage";
    hash = "sha256-AH4sNhz1Qs71xj4H3Kt4JDSnxof/4t9NPGQ/tUr4Uog=";
  };

  # This is the same extraction wrapType2 builds internally, so it costs no
  # extra store space. Taking the icon from it keeps the package to a single
  # hash that `nix-update` can bump on its own.
  appimageContents = appimageTools.extract { inherit pname version src; };

  desktopItem = makeDesktopItem {
    name = pname;
    desktopName = "OpenUtau (latest)";
    comment = "Open source singing synthesis platform and UTAU successor";
    genericName = "Utau";
    startupWMClass = "OpenUtau";
    icon = pname;
    exec = pname;
    categories = [
      "AudioVideo"
      "Audio"
      "Midi"
    ];
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # The self-contained .NET 10 build needs ICU from the host; the FHS profile
  # appimageTools ships does not include it.
  extraPkgs = pkgs: [ pkgs.icu ];

  extraInstallCommands = ''
    install -Dm644 ${appimageContents}/OpenUtau.png $out/share/icons/hicolor/512x512/apps/${pname}.png
    install -Dm644 ${desktopItem}/share/applications/${pname}.desktop $out/share/applications/${pname}.desktop
  '';

  # Newer upstream releases are published as prereleases (for example
  # 0.1.577.16-alpha), so nix-update has to be told to consider them.
  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--flake"
      "--version=unstable"
    ];
  };

  meta = {
    description = "Upstream OpenUtau (official release build)";
    homepage = "https://github.com/openutau/OpenUtau";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
