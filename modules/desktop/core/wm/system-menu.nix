{ pkgs, lib, config, ... }: let
  cfg = config.modules.desktop;

  system-menu = pkgs.writeShellApplication {
    name = "system-menu";
    runtimeInputs = with pkgs; [
      coreutils
      gnused
      jq
      procps
      tofi
      wireplumber
    ];

    text = /* bash */ ''
      choice=$(tofi --require-match=true <<<"Set colorscheme
      Toggle bar
      Sound") || exit 0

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
        "Sound")
          sinks=$(wpctl list audio sinks) || exit 0
          [ -n "$sinks" ] || exit 0

          sink_entries=
          default_label=none
          while IFS=$'\t' read -r id name _ marker; do
            [ -n "$id" ] || continue
            description=$(wpctl inspect "$id" | sed -n 's/^.*node\.description = "\(.*\)"$/\1/p')
            if [ -z "$description" ]; then
              description="$name"
            fi
            if [ "$marker" = "*" ]; then
              default_label="$description"
              description="* $description"
            fi
            sink_entries+="$description"$'\t'"$id"$'\n'
          done <<<"$sinks"
          [ -n "$sink_entries" ] || exit 0

          sound_choice=$(tofi --require-match=true <<<"Output: $default_label") || exit 0

          case "$sound_choice" in
            "Output:"*)
              choice=$(cut -f1 <<<"$sink_entries" | tofi --require-match=true) || exit 0
              [ -n "$choice" ] || exit 0

              sink_id=
              while IFS=$'\t' read -r label id; do
                if [ "$label" = "$choice" ]; then
                  sink_id="$id"
                  break
                fi
              done <<<"$sink_entries"
              [ -n "$sink_id" ] || exit 0

              wpctl set-default "$sink_id"
              ;;
            *)
              exit 0
              ;;
          esac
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
