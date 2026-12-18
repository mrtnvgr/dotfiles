{ pkgs, lib, config, ... }: let
  cfg = config.modules.desktop;

  system-menu = pkgs.writeShellApplication {
    name = "system-menu";
    runtimeInputs = with pkgs; [
      coreutils
      jq
      tofi
    ];

    text = /* bash */ ''
      choice=$(tofi --require-match=true <<<"Colorscheme") || exit 0

      case "$choice" in
        Colorscheme)
          current=$(oxidec colorscheme status --json | jq -r '.name')
          color_entries=$(oxidec colorscheme list --json | jq -r --arg current "$current" '
            .[]
            | "\(.)\(if . == $current then " (✔)" else "" end)\t\(.)"
          ')
          color_list=$(cut -f1 <<<"$color_entries")

          choice=$(tofi --require-match=true <<<"$color_list") || exit 0
          [ -n "$choice" ] || exit 0

          name=
          while IFS=$'\t' read -r label scheme; do
            if [ "$label" = "$choice" ]; then
              name="$scheme"
              break
            fi
          done <<<"$color_entries"
          [ -n "$name" ] || exit 0

          oxidec colorscheme set "$name"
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
