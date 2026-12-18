{ pkgs, lib, config, ... }: let
  cfg = config.modules.desktop;

  flac2opus = pkgs.writeScriptBin "flac2ogg" /* bash */ ''
    find . -name "*.flac" | parallel --bar "ffmpeg -i {} -c:a libopus -b:a 192k -map_metadata 0 {.}.opus && rm {}"
  '';
in {
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      xdg-utils

      ripgrep
      jq

      xxd
      colordiff

      parallel

      # my custom scripts
      flac2opus

      wl-clipboard

      brightnessctl

      libnotify
    ];
  };
}
