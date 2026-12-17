{ lib, config, ... }: {
  config = lib.mkIf config.modules.desktop.enable {
    # Prefer keeping application memory in RAM over swapping while idle
    boot.kernel.sysctl."vm.swappiness" = 10;
  };
}
