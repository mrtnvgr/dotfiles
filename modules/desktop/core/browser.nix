{ pkgs, lib, config, user, ... }: let
  cfg = config.modules.desktop;
in {
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.google-chrome ];

    home-manager.users.${user} = {
      home.sessionVariables.BROWSER = "google-chrome";
    };
  };
}
