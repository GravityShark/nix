# man `home-configuration.nix(5)` or `nixos-help` or https://nixos.org/nixos/options.html).

{ pkgs, ... }:

{
  mime.enable = true;
  scripts.enable = true;

  desktop = {
    niri.enable = true;
    noctalia.enable = true;
    stylix = {
      enable = true;
      theme = "rose-pine";
    };
  };

  apps = {
    anki.enable = true;
    fastfetch.enable = true;
    fish.enable = true;
    fonts.enable = true;
    fzf.enable = true;
    ghostty.enable = true;
    minecraft.enable = true;
    neovim.enable = true;
    obs.enable = true;
    ocr.enable = true;
    rustfava.enable = true;
    syncthing.enable = true;
    tmux.enable = true;
    zen-browser.enable = true;
  };

  service = {
    emacs.enable = false;
    keepassxc.enable = true;
    notes-backup.enable = true;
    swayidle.enable = false;
  };

  home.stateVersion = "25.11"; # Read Home Manager release notes when changing.

  ################################## Extra ###################################

  # xdg.configFile."MangoHud/MangoHud.conf".source = ../../dump/.config/MangoHud/MangoHud.conf;
  xdg.configFile."MControlCenter.conf".source = ../../dump/.config/MControlCenter.conf;

  ## Other programss
  programs = {
    mangohud.enable = false;
    mpv.enable = true;
  };

  ## Packages
  home.packages = with pkgs; [
    ## Apps
    baobab
    chromium
    (discord-canary.override {
      withOpenASAR = true;
      withVencord = true;
    })
    gnome-system-monitor
    koreader
    # pear-desktop
    # racket
    # selectdefaultapplication
    super-productivity
    zeal

    ## Media
    audacity
    easyeffects
    # gnome-sound-recorder
    kdePackages.kdenlive # Video editor (I should enable gpu when using this)
    krita # Drawing

    ## Specific file type
    nautilus
    qbittorrent
    swayimg

    ## Work
    # caprine #doesnt work anymore
    onlyoffice-desktopeditors
    # pdfarranger
    python314
    sublime4
    # teams-for-linux
    # telegram-desktop
    # zoom-us

    ## CLIs
    _7zz-rar
    # aria2
    # aria2p
    gnumake
    go-mtpfs
    # net-tools
    # ntfs3g
    # traceroute
    uv
    # wget
    wl-clipboard
    yt-dlp
    ytfzf

    ## Gaming
    # (bottles.override { removeWarningPopup = true; })
    # dolphin-emu
    faugus-launcher
    # gamescope
    # osu-lazer-bin
    # rare
    # umu-launcher
    # vkbasalt
    # wineWow64Packages.stable
    # wineWow64Packages.staging
    # wineWow64Packages.stagingFull
    # wineWow64Packages.waylandFull

    dwarfs
    # bubblewrap
    # fuse-overlayfs
  ];
}
