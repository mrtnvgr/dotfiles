{ pkgs, lib, config, ... }: let
  cfg = config.modules.desktop;

  monitor-menu = pkgs.writeShellApplication {
    name = "monitor-menu";
    runtimeInputs = with pkgs; [
      coreutils
      hyprland
      jq
      libnotify
      tofi
    ];

    text = /* bash */ ''
      monitors=$(hyprctl monitors all -j)

      monitor_entries=$(jq -r '
        def clean_vendor: sub(" (Corporation|Corp\\.?|Inc\\.?|Incorporated|Ltd\\.?|Limited|LLC|GmbH|Co\\.,? ?Ltd\\.?)$"; ""; "i");
        .[]
        | ((.make // "" | clean_vendor) + " " + (.model // "") | gsub("^ +| +$"; "")) as $label
        | "\($label) (\(if .disabled then "✖" else "✔" end))\t\(.name)"
      ' <<<"$monitors")
      monitor_list=$(cut -f1 <<<"$monitor_entries")

      choice=$(printf '%s\n' "$monitor_list" | tofi --require-match=true) || exit 0
      [ -n "$choice" ] || exit 0
      name=
      while IFS=$'\t' read -r label monitor_name; do
        if [ "$label" = "$choice" ]; then
          name="$monitor_name"
          break
        fi
      done <<<"$monitor_entries"
      [ -n "$name" ] || exit 0

      monitor=$(jq -c --arg name "$name" '.[] | select(.name == $name)' <<<"$monitors")
      disabled=$(jq -r '.disabled' <<<"$monitor")
      current_mode=$(jq -r '"\(.width)x\(.height)@\(.refreshRate | round)Hz"' <<<"$monitor")

      if [ "$disabled" = "true" ]; then
        toggle="Enable"
      else
        toggle="Disable"
      fi

      actions="$toggle
      Mode: $current_mode"

      choice=$(printf '%s\n' "$actions" | tofi --require-match=true) || exit 0

      case "$choice" in
        Enable)
          # TODO: scale is hardcoded for now, it resets to 1.5 for my laptop
          hyprctl eval "hl.monitor({ output = '$name', disabled = false, scale = 1.0 })"
          ;;
        Disable)
          if [ "$(jq '[.[] | select(.disabled | not)] | length' <<<"$monitors")" -le 1 ]; then
            notify-send --urgency=critical "Cannot disable the last active monitor"
            exit 0
          fi
          hyprctl eval "hl.monitor({ output = '$name', disabled = true })"
          ;;
        Mode:*)
          mode=$(jq -r '.availableModes[]' <<<"$monitor" |
            sort -rVu |
            tofi --require-match=true --num-results=0) || exit 0
          [ -n "$mode" ] || exit 0
          # TODO: scale is hardcoded for now, it resets to 1.5 for my laptop
          hyprctl eval "hl.monitor({ output = '$name', mode = '$mode', scale = 1.0 })"
          ;;
        *)
          exit 0
          ;;
      esac
    '';
  };
in {
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ monitor-menu ];
  };
}
