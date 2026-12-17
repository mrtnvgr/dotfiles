{ pkgs, user, ... }: {
  imports = [
    # Personal base (base with secrets)
    ../thlix

    ./secrets/bitwig.nix

    ./uni.nix
    ./vpn.nix
  ];

  modules.laptop = {
    enable = true;
    # TODO: hibernation
  };

  modules.desktop = {
    trash.enable = true;

    boot.silent = true;

    dev.enable = true;
    dev.c.enable = true;

    # apps.calibre.enable = true;
    apps.openutau.enable = true;

    audio.rt.enable = true;

    daws.bitwig = {
      enable = true;
      themer.enable = false; # half-broken :/
    };

    audio.plugins.native.enable = true;

    audio.plugins.wine.enable = true;

    games.steam.enable = true;
  };

  services.getty.autologinUser = user;

  # Presets
  # systemd.user.tmpfiles.rules = [
  #   "L /home/${user}/.local/share/vital/User/Presets - - - - /home/${user}/Samples/Presets/Vital"
  #   "L \"/home/${user}/.local/documents/Surge XT/Patches\" - - - - /home/${user}/Samples/Presets/Surge"
  #   "L \"/home/${user}/.config/DecentSampler/Sample Libraries\" - - - - /home/${user}/Samples/Presets/DecentSampler"
  #
  #   "L \"/home/${user}/.local/documents/Surge XT/Wavetables\" - - - - /home/${user}/Samples/Wavetables"
  #   # TODO: link wavetables for vital
  # ];
  # TODO: Set dark mode by default here (/home/user/.local/documents/Surge XT/SurgeXTUserDefaults.xml)
  # TODO: move to modules.desktop.audio = {
  #   wavetables = "...";
  #
  #   plugins.vital.userPresets = "...";
  #   plugins.surge.userPresets = "...";
  #   plugins.vital.userWavetables = "...";
  #   plugins.surge.userWavetables = "...";
  # };

  environment.systemPackages = with pkgs; [
    tor-browser
    qbittorrent
    libreoffice
    splicedd
    krita
    opencode
  ];

  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 16*1024;
  }];

  # TODO: modules.generic.moviesPath = "..."? (if set enable jellyfin)
  # services.jellyfin = {
  #   enable = true;
  #   openFirewall = true;
  # };

  # TODO: migrate to btrfs, check out vimjoyer auto partition video

  networking.hosts."46.39.6.229" = ["cloud"];

  modules.generic.services.syncthing = {
    enable = true;
    devices."Phone" = "G3NVZ6A-T7YX5EI-RTP2PKL-LJOVBI4-FQMRYRP-VZXTMZK-4V5D66B-37NNNAD";

    folders."Music" = {
      id = "60108-v4ntl";
      path = "/home/${user}/Music";
      devices = [ "Phone" ];
    };
  };

  # services.flatpak = {
  #   enable = true;
  # };
}
