{ config, lib, ... }: let
  cfg = config.modules.desktop.audio.rt;
in {
  options.modules.desktop.audio.rt = {
    enable = lib.mkEnableOption "tweaks for real-time audio";
  };

  config = lib.mkIf cfg.enable {
    # powerManagement.cpuFreqGovernor = "performance";
    boot.kernel.sysctl."vm.swappiness" = 10;

    boot.kernelParams = [ "threadirqs" ];

    security.pam.loginLimits = [
      {
        domain = "@audio";
        item = "memlock";
        type = "-";
        value = "unlimited";
      }

      {
        domain = "@audio";
        item = "rtprio";
        type = "-";
        value = "99";
      }

      {
        domain = "@audio";
        item = "nofile";
        type = "soft";
        value = "99999";
      }

      {
        domain = "@audio";
        item = "nofile";
        type = "hard";
        value = "99999";
      }
    ];

    services.udev.extraRules = ''
      KERNEL=="rtc0", GROUP="audio"
      KERNEL=="hpet", GROUP="audio"
      DEVPATH=="/devices/virtual/misc/cpu_dma_latency", OWNER="root", GROUP="audio", MODE="0660"
    '';
  };
}
