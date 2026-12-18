{ pkgs, lib, config, ... }: let
  cfg = config.modules.desktop;

  system-menu = pkgs.writeShellApplication {
    name = "system-menu";
    runtimeInputs = with pkgs; [
      coreutils
      jq
      procps
      tofi
    ];

    text = /* bash */ ''
      choice=$(tofi --require-match=true <<<"Set colorscheme
      Toggle bar") || exit 0

      case "$choice" in
        "Set colorscheme")
          color_list=$(oxidec colorscheme list --json | jq -r 'sort[]') || exit 0
          [ -n "$color_list" ] || exit 0

          choice=$(tofi --require-match=true <<<"$color_list") || exit 0
          [ -n "$choice" ] || exit 0

          oxidec colorscheme set "$choice"
          ;;
        "Toggle bar")
          pkill -SIGUSR1 waybar || true
          ;;
        *)
          exit 0
          ;;
      esac
    '';
  };
in {
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ system-menu ];
  };
}
