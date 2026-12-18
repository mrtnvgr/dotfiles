{ ... }: {
  imports = [
    ./boot

    ./firmware.nix
    ./graphics.nix
    ./sound.nix
    ./sysctl.nix
    ./multimedia.nix
    ./fonts.nix
    ./gtk.nix
    ./packages.nix
    ./network.nix
    ./kvm.nix
    ./xdg.nix
    ./explorer.nix
    ./cursors.nix
    ./delta.nix
    ./fat.nix

    ./oxidec.nix

    ./wayland.nix
    ./lock.nix
    ./wm
    ./term.nix
    ./bar.nix
    ./fnott.nix
    ./launcher
    ./browser.nix
  ];
}
