_: {
  nixpkgs.overlays = [
    (final: prev: import ../pkgs {
      pkgs = final;
      basePkgs = prev;
      inherit (prev) lib;
    })
  ];
}
