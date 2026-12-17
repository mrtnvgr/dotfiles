{ lib, config, inputs, ... }: let
  cfg = config.modules.desktop.games.steam;
in {
  imports = [ inputs.nix-gaming.nixosModules.platformOptimizations ];

  options.modules.desktop.games.steam = {
    enable = lib.mkEnableOption "Steam";
  };

  config = lib.mkIf cfg.enable {
    programs.steam = {
      enable = true;
      platformOptimizations.enable = true;

      remotePlay.openFirewall = true;

      # for wayland
      # TODO: move to wayland?
      extest.enable = true;

      # extraCompatPackages = [ pkgs.proton-ge-bin ];
    };

    # NOTE: gamescope.capSysNice -> fail in steam
    programs.gamescope.enable = true;

    programs.gamemode = {
      enable = true;

      settings.general = {
        renice = 10;
        igpu_desiredgov = "performance";
      };
    };
  };
}
