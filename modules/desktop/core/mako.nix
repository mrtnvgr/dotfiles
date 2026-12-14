{ config, lib, pkgs, user, ... }: let
  cfg = config.modules.desktop;
in {
  config = lib.mkIf cfg.enable {
    home-manager.users.${user} = {
      services.mako.enable = true;

      oxidec.files.".config/mako/config".text = ''
        font=${cfg.theme.font.name} 12
        background-color={{ background }}
        text-color={{ text }}
        border-color={{ accent }}
        border-size=2
        border-radius=0
        padding=8
        margin=8
        width=280
        max-icon-size=32
        default-timeout=5000
        anchor=bottom-right
        layer=top
        progress-color=over {{ accent }}

        [urgency=low]
        border-color={{ gray2 }}

        [urgency=critical]
        border-color={{ red }}
      '';

      oxidec.reloaders."mako.sh".text = "${pkgs.mako}/bin/makoctl reload || true";
    };
  };
}
