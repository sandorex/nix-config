{ flake, config, pkgs, pkgsUnstable, lib, ... }:

{
  imports = [
    flake.nixosModules.workstation

    ./networking.nix
    ./hardware-configuration.nix
    ./disks.nix
  ];

  system.stateVersion = "25.05";

  users.users.${config.my.user} = {
    isNormalUser = true;
    description = "${config.my.user}";
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout" # arduino
    ];
  };

  my = {
    zsh.enable = true;
    libvirtd.enable = true;
    podman.enable = true;
    bluetooth.enable = true;
    printing.enable = true;
    gaming.enable = true;
    flatpak.enable = true;
    apps = {
      base.enable = true;
      standard.enable = true;
      terminal.enable = true;

      dotfiles.enable = true;
    };

    update-reminder.enable = true;

    pipewire.enable = true;
    kde.enable = true;
    plasma-login-manager.enable = true;
  };

  environment.systemPackages = with pkgs; [
    # browsers
    librewolf
    (vivaldi.override {
      # NOTE --password-store is for messing with window managers others might be useless
      commandLineArgs = "--ignore-gpu-blocklist --enable-zero-copy --password-store=kwallet6";
    })

    # other apps
    libreoffice
    krita
    inkscape
    orca-slicer
    qbittorrent       # the torrent
    gale              # game mod manager
    obs-studio        # recording

    # utilties
    ffmpeg
    mc                # midnight commander file manager
    yt-dlp            # youtube downloader
    nushell           # the best shell
    buildah           # container builder thingy
    gvisor            # container runtime thingy
    bubblewrap        # sandboxing
    btop              # tui system monitor
    rofi              # for some scripts
    mpv               # scriptable media player
    proycon-wayout    # wayland text widget thingy
    nvtopPackages.amd # gpu usage monitor
    btrfs-progs       # btrfs tools # TODO is this the right place to put it?

    # theming / extras
    my.breezex # cursor theme
  ];

  services.udev.packages = with pkgs; [
    # arduino and many related devices (like usbasp programmer) will be user accessible
    platformio-core.udev
  ];

  systemd.user.services.index-projects =
  let
    home = "/home/${config.my.user}";
    indexer-script = "${home}/.bin/project-indexer"; # TODO use it from dotfiles dir?
    directories = {
      "${home}/Projects" = [
        "${home}/Projects/hdd1"
        "${home}/Projects/hdd2"
      ];
    };
  in {
    description = "Index projects";
    path = [ pkgs.bash ];
    serviceConfig = {
      Type = "oneshot";
      User = config.my.user;
    };

    enableStrictShellChecks = true;
    script = lib.pipe directories [
      # basically just index each directory
      (builtins.mapAttrs (target: dirs: "${indexer-script} ${target} ${builtins.concatStringsSep " " dirs}"))
      builtins.attrValues
      (builtins.concatStringsSep "\n")
    ];
  };

  systemd.user.timers.index-projects = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      RandomizedDelaySec = "1min";          # delay on boot
      OnCalendar = "*-*-* 00..23/6:00:00";  # every 6 hours
      Persistent = true;                    # run immediately if last interval was missed
    };
  };

  # # install zerotier but do not autostart it
  # services.zerotierone.enable = true;
  # systemd.services.zerotierone.wantedBy = lib.mkForce [];

  programs.kdeconnect.enable = true;

  # manual sandboxing
  programs.firejail.enable = true;

  # shell session pool
  my.shpool = {
    enable = true;
    autostart = true;
  };

  # ext. monitor brightness control
  my.ddcutil.enable = true;

  my.flatpak.install = [
    "com.stremio.Stremio"
    "md.obsidian.Obsidian"
    "org.freecad.FreeCAD"
    "org.kde.kdenlive"
    "com.discordapp.Discord"
    "org.pipewire.Helvum"
  ];

  # apply flatpak permission overrides
  my.flatpak.overrides = [
    "global"
    "com.heroicgameslauncher.hgl"
    "com.usebottles.bottles"
    "io.github.Faugus.faugus-launcher"
    "net.lutris.Lutris"
  ];

  my.dotfiles.enabled = with config.my.dotfiles.configs; [
    assets
    zsh
    helix
    rofi
  ];

  # make 'nixos-rebuild build-vm' a lot faster
  virtualisation.vmVariant.virtualisation = {
    memorySize = 8192;
    cores = 6;
  };
}
