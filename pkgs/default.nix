{ pkgs, basePkgs ? pkgs, lib ? pkgs.lib }:
let
  packageDirs = lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./.);

  packages = lib.fix (self:
    let
      # `basePkgs` is the package set without this repo's packages. It lets
      # packages override the nixpkgs version of themselves without recursing
      # through `self`.
      callPackage = lib.callPackageWith (pkgs // self // { inherit basePkgs; });
    in
    lib.mapAttrs (name: _: callPackage (./. + "/${name}/package.nix") { }) packageDirs);
in
packages
