{ lib, config, user, ... }: let
  cfg = config.modules.desktop.dev.java;
in {
  options.modules.desktop.dev.java = {
    enable = lib.mkEnableOption "Java dev env";
  };

  config = lib.mkIf cfg.enable {
    programs.java.enable = true;

    home-manager.users.${user} = {
      programs.nixvim.plugins.lsp.servers.jdtls.enable = true;
    };
  };
}
