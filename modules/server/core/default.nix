{ lib, ... }: {
  options.modules.server = {
    enable = lib.mkEnableOption "server profile";
  };

  imports = [
    ./bloat.nix
    ./fail2ban.nix
  ];
}
