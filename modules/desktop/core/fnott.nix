{ config, lib, pkgs, user, ... }: let
  cfg = config.modules.desktop;
in {
  config = lib.mkIf cfg.enable {
    home-manager.users.${user} = { config, ... }: {
      services.fnott = {
        enable = true;
        configFile = "${config.xdg.configHome}/fnott/theme.ini";
      };

      xdg.dataFile."dbus-1/services/fnott.service".text = lib.mkForce ''
        [D-BUS Service]
        Name=org.freedesktop.Notifications
        Exec=${pkgs.fnott}/bin/fnott -c ${config.xdg.configHome}/fnott/theme.ini
        SystemdService=fnott.service
      '';

      oxidec.files.".config/fnott/theme.ini".text = ''
        title-format=
        title-font=${cfg.theme.font.name}:size=16
        title-color={{ text | strip }}ff
        summary-font=${cfg.theme.font.name}:size=16
        summary-color={{ text | strip }}ff
        summary-format=<b>%s</b>
        body-font=${cfg.theme.font.name}:size=16
        body-color={{ text | strip }}ff
        body-format=%b

        background={{ background | strip }}ff
        border-color={{ accent | strip }}ff
        border-size=2
        border-radius=0
        padding-vertical=10
        padding-horizontal=10
        edge-margin-vertical=10
        edge-margin-horizontal=10
        notification-margin=10
        max-width=0
        max-icon-size=32
        default-timeout=5
        anchor=bottom-right
        layer=top
        progress-color={{ accent | strip }}ff

        [low]
        background={{ background | strip }}ff
        border-color={{ gray2 | strip }}ff
        title-color={{ text | strip }}ff
        summary-color={{ text | strip }}ff
        body-color={{ text | strip }}ff

        [critical]
        background={{ background | strip }}ff
        border-color={{ red | strip }}ff
      '';

      oxidec.reloaders."fnott.sh".text = "${pkgs.systemd}/bin/systemctl --user restart fnott || true";
    };
  };
}
