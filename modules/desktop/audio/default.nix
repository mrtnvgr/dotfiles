{ lib, ... }: {
  imports = [
    ./plugins
  ];

  options.modules.desktop.paths.samples = lib.mkOption {
    type = with lib.types; nullOr singleLineStr;
    default = null;
  };
}
