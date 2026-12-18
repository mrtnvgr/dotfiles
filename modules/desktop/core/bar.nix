{ pkgs, lib, config, user, ... }: let
  cfg = config.modules.desktop;

  style = ''
    * {
      border: none;
      border-radius: 0;
      box-shadow: none;
      min-height: 0;
      margin: 0;
      padding: 0;

      font-family: "${cfg.theme.font.name}", sans-serif;
      font-size: 13px;
    }

    window#waybar {
      background-color: transparent;
    }

    window#waybar > box {
      background-color: {{ background }};
      color: {{ text }};
      border: 2px solid {{ accent }};
      margin: 8px 10px 0;
    }

    #workspaces {
      margin-left: 8px;
    }

    #workspaces button {
      background-color: transparent;
      border: 2px solid transparent;
      padding: 2px 3px;
      margin: 4px 2px;
    }

    #workspaces button:nth-child(1) {
      color: {{ red }};
    }
    #workspaces button.visible.hosting-monitor:nth-child(1) {
      border-color: {{ red }};
    }

    #workspaces button:nth-child(2) {
      color: {{ green }};
    }
    #workspaces button.visible.hosting-monitor:nth-child(2) {
      border-color: {{ green }};
    }

    #workspaces button:nth-child(3) {
      color: {{ yellow }};
    }
    #workspaces button.visible.hosting-monitor:nth-child(3) {
      border-color: {{ yellow }};
    }

    #workspaces button:nth-child(4) {
      color: {{ blue }};
    }
    #workspaces button.visible.hosting-monitor:nth-child(4) {
      border-color: {{ blue }};
    }

    #workspaces button:nth-child(5) {
      color: {{ purple }};
    }
    #workspaces button.visible.hosting-monitor:nth-child(5) {
      border-color: {{ purple }};
    }

    #workspaces button:nth-child(6) {
      color: {{ pink }};
    }
    #workspaces button.visible.hosting-monitor:nth-child(6) {
      border-color: {{ pink }};
    }

    #workspaces button:nth-child(7) {
      color: {{ teal }};
    }
    #workspaces button.visible.hosting-monitor:nth-child(7) {
      border-color: {{ teal }};
    }

    #workspaces button:nth-child(8) {
      color: {{ orange }};
    }
    #workspaces button.visible.hosting-monitor:nth-child(8) {
      border-color: {{ orange }};
    }

    #workspaces button.empty {
      opacity: 0.5;
    }
    #workspaces button.visible.hosting-monitor {
      opacity: 1;
    }

    tooltip {
      background-color: {{ background }};
      border: 2px solid {{ blue }};
    }

    tooltip label {
      color: {{ text }};
    }

    /* Tray/app context menus (GTK popups) */
    menu {
      background-color: {{ background }};
      color: {{ text }};
      border: 2px solid {{ accent }};
      padding: 4px;
    }

    menu menuitem {
      padding: 4px 8px;
    }

    menu menuitem:hover {
      background-color: {{ gray }};
    }

    menu separator {
      background-color: {{ gray2 }};
      min-height: 1px;
    }

    /* Modules */
    #battery,
    #clock,
    #wireplumber,
    #backlight,
    #tray {
      padding: 0 8px;
      margin: 4px;
      font-weight: bold;
    }

    #wireplumber {
      color: {{ red }};
    }
    #wireplumber.muted {
      color: {{ text }};
    }

    #backlight {
      color: {{ yellow }};
    }

    #battery {
      color: {{ blue }};
    }

    #clock {
      color: {{ purple }};
    }

    @keyframes blink_red {
      to { background-color: {{ red }}; }
    }

    .discharging.warning,
    .discharging.critical,
    .discharging.urgent {
      animation-name: blink_red;
      animation-duration: 1s;
      animation-timing-function: linear;
      animation-iteration-count: infinite;
      animation-direction: alternate;
    }
  '';

  settings = [{
    layer = "top";

    modules-left = [ "hyprland/workspaces" ];
    modules-center = [ "tray" ];
    modules-right = [ "backlight" "wireplumber" "battery" "clock" ];

    "hyprland/workspaces" = {
      persistent-workspaces."*" = [ 1 2 3 4 5 6 7 8 ];
      ignore-workspaces = [ "^parking-.*" ];
    };

    tray = {
      icon-size = 16;
      spacing = 10;
    };

    wireplumber = {
      format = "{icon} {volume}%";
      format-muted = "󰝟 {volume}%";
      on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      format-icons = [ "" "" "" ];
      max-volume = 300;
    };

    backlight = {
      format = "{icon} {percent}%";
      format-icons = [ "" "" ];
    };

    battery = {
      interval = 10;
      states.warning = 30;
      states.critical = 15;
      format = "󰂄 {capacity}%";
      format-discharging = "{icon} {capacity}%";
      format-icons = [ "󰂎" "󰁻" "󰁾" "󰂀" "󰁹" ];
    };

    clock = {
      interval = 1;
      format = " {:%H:%M}";
      format-alt = " {:%e %B %Y}";
      tooltip = false;
    };
  }];
in {
  config = lib.mkIf cfg.enable {
    home-manager.users.${user} = {
      programs.waybar = {
        enable = true;
        systemd.enable = true;
        inherit settings;
      };

      oxidec.files.".config/waybar/style.css".text = style;
      oxidec.reloaders."waybar.sh".text = "${pkgs.procps}/bin/pkill -u $USER -USR2 waybar || true";
    };
  };
}
