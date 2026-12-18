{ lib, config, user, pkgs, ... }: let
  cfg = config.modules.desktop;
in {
  home-manager.users.${user} = lib.mkIf cfg.enable {
    home.packages = [ pkgs.tofi ];

    oxidec.files.".config/tofi/config".text = /* ini */ ''
      font = "${cfg.theme.font.name}"
      font-size = 14

      prompt-text = ""
      prompt-color = {{ accent }}

      background-color = {{ background }}
      text-color = {{ text }}
      input-color = {{ text }}
      text-cursor = true
      text-cursor-style = block
      text-cursor-color = {{ text }}
      text-cursor-background = {{ background }}
      default-result-color = {{ text }}
      selection-color = {{ accent }}
      selection-match-color = {{ accent }}
      selection-background = #00000000

      outline-width = 0
      border-width = 2
      border-color = {{ accent }}
      corner-radius = 0

      width = 560
      height = 247
      padding-top = 10
      padding-bottom = 10
      padding-left = 12
      padding-right = 12
      num-results = 8
      result-spacing = 2
      anchor = center

      fuzzy-match = true
      require-match = false
    '';
  };
}
