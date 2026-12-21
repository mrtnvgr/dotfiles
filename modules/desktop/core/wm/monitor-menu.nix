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
      current_scale=$(jq -r '.scale // 1' <<<"$monitor")
      mirror_label=$(jq -r --arg name "$name" '
        def clean_vendor: sub(" (Corporation|Corp\\.?|Inc\\.?|Incorporated|Ltd\\.?|Limited|LLC|GmbH|Co\\.,? ?Ltd\\.?)$"; ""; "i");
        (.[] | select(.name == $name) | .mirrorOf) as $mirror_of
        | if $mirror_of == "none" then
            "<none>"
          else
            (.[] | select((.id | tostring) == $mirror_of)
              | ((.make // "" | clean_vendor) + " " + (.model // "") | gsub("^ +| +$"; ""))) // $mirror_of
          end
      ' <<<"$monitors")

      if [ "$disabled" = "true" ]; then
        toggle="Enable"
      else
        toggle="Disable"
      fi

      actions="$toggle
      Mode: $current_mode
      Scale: $current_scale
      Mirror of: $mirror_label"

      choice=$(printf '%s\n' "$actions" | tofi --require-match=true) || exit 0

      case "$choice" in
        Enable)
          hyprctl eval "hl.monitor({ output = '$name', disabled = false, scale = $current_scale })"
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
          hyprctl eval "hl.monitor({ output = '$name', mode = '$mode', scale = $current_scale })"
          ;;
        Scale:*)
          scale=$(printf '%s\n' 0.5 0.75 1 1.25 1.5 1.75 2 2.5 3 |
            tofi --require-match=true --num-results=0) || exit 0
          [ -n "$scale" ] || exit 0
          hyprctl eval "hl.monitor({ output = '$name', scale = $scale })"
          ;;
        Mirror\ of:*)
          target_entries=$(jq -r --arg name "$name" '
            def clean_vendor: sub(" (Corporation|Corp\\.?|Inc\\.?|Incorporated|Ltd\\.?|Limited|LLC|GmbH|Co\\.,? ?Ltd\\.?)$"; ""; "i");
            .[]
            | select(.name != $name and (.disabled | not) and .mirrorOf == "none")
            | ((.make // "" | clean_vendor) + " " + (.model // "") | gsub("^ +| +$"; "")) as $label
            | "\($label)\t\(.name)"
          ' <<<"$monitors")
          target_list="<Disable mirroring>"
          if [ -n "$target_entries" ]; then
            target_list+=$'\n'"$(cut -f1 <<<"$target_entries")"
          fi

          choice=$(printf '%s\n' "$target_list" | tofi --require-match=true) || exit 0
          [ -n "$choice" ] || exit 0

          if [ "$choice" = "<Disable mirroring>" ]; then
            hyprctl eval "hl.monitor({ output = '$name', mirror = \"\" })"
            exit 0
          fi

          target=
          while IFS=$'\t' read -r label target_name; do
            if [ "$label" = "$choice" ]; then
              target="$target_name"
              break
            fi
          done <<<"$target_entries"
          [ -n "$target" ] || exit 0

          if [ "$disabled" = "true" ]; then
            hyprctl eval "hl.monitor({ output = '$name', mirror = '$target', disabled = false, scale = $current_scale })"
          else
            hyprctl eval "hl.monitor({ output = '$name', mirror = '$target' })"
          fi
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
