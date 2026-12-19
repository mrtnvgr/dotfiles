{ pkgs, lib, config, ... }: let
  cfg = config.modules.desktop;

  exit-menu = pkgs.writeShellApplication {
    name = "exit-menu";
    runtimeInputs = with pkgs; [
      coreutils
      hyprland
      systemd
      tofi
    ];

    text = /* bash */ ''
      choice=$(tofi --require-match=true <<<"Exit to TTY
      Hibernate
      Restart
      Shutdown") || exit 0

      case "$choice" in
        "Exit to TTY")
          hyprctl dispatch 'hl.dsp.exit()'
          ;;
        "Hibernate")
          lock -fork-on-lock
          systemctl hibernate
          ;;
        "Restart")
          systemctl reboot
          ;;
        "Shutdown")
          systemctl poweroff
          ;;
        *)
          exit 0
          ;;
      esac
    '';
  };
in {
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ exit-menu ];
  };
}
