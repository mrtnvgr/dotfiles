{ pkgs, lib, config, user, ... }: let
  cfg = config.modules.desktop;
in {
  imports = [
    ./polkit.nix
    ./monitor-menu.nix
    ./system-menu.nix
  ];

  config = lib.mkIf cfg.enable {
    xdg.portal = {
      extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
      configPackages = [ pkgs.hyprland ];
    };

    home-manager.users.${user} = { config, ... }: {
      programs.bash.profileExtra = /* bash */ ''
        # Launch WM/DE on TTY1, return to TTY when exiting
        [ "$(tty)" = "/dev/tty1" ] && start-hyprland >/dev/null
      '';

      wayland.windowManager.hyprland = {
        enable = true;
        systemd.enableXdgAutostart = true;

        # home.stateVersion <= 26.05
        configType = "lua";

        settings = {
          env = with builtins; attrValues (mapAttrs
            (name: value: { _args = [ name (toString value) ]; })
            (config.home.sessionVariables // config.programs.bash.sessionVariables)
          );
        };

        extraConfig = lib.fileContents ./hyprland.lua;

        plugins = [ pkgs.hyprlandPlugins.hypr-darkwindow ];
      };

      home.pointerCursor.hyprcursor.enable = true;

      oxidec.files.".config/hypr/hyprland-colors.lua".text = /* tera */ ''
        hl.config({
            ["general"] = {
                ["col.active_border"] = "rgb({{ accent | strip }})",
                ["col.inactive_border"] = "rgb({{ gray2 | strip }})"
            },
            ["misc"] = {
                ["background_color"] = "rgb({{ void | strip }})"
            }
        })
      '';

      oxidec.reloaders."hyprland.sh".text = /* sh */ ''
        ${pkgs.hyprland}/bin/hyprctl reload >/dev/null
      '';
    };
  };
}
