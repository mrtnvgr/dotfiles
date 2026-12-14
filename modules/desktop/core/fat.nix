{ pkgs, lib, config, ... }: {
  config = lib.mkIf config.modules.desktop.enable {
    environment.systemPackages = with pkgs; [ fatsort ];
    boot.supportedFilesystems = [ "ntfs" "exfat" "vfat" ];
  };
}
