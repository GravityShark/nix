# man `configuration.nix(5)` or `nixos-help` or https://nixos.org/nixos/options.html).

{ pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  desktop = {
    display-server = "niri";
    login-manager = "greetd";
  };

  apps = {
    adb.enable = false;
    atk.enable = true;
    distrobox.enable = false;
    gamemode.enable = false;
    gpu-screen-recorder.enable = true;
    openrazer.enable = false;
    steam.enable = true;
    vial.enable = true;
    waydroid.enable = false;
    winboat.enable = false; # FIX: Winboat fails to compile for somereason
  };

  system = {
    doas.enable = true;
    drag-click.enable = true;
    intel.enable = true;
    # lanzaboote.enable = true;
    msi.enable = true;
    nvidia.enable = true;
    systemd-boot.enable = true;
    thp.enable = true;
    zram.enable = true;
  };

  service = {
    bluetooth.enable = true;
    disks.enable = true;
    flatpak.enable = true;
    kanata.enable = true;
    llama-cpp.enable = false;
    networking.enable = true;
    pipewire.enable = true;
    power-management.enable = true;
    printing.enable = true;
    wayland-pipewire-idle-inhibit.enable = true;
  };

  # Helpful scripts for updating and maintaining the system
  update-scripts.enable = true;

  # https://wiki.nixos.org/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "25.11";

  ################################## Extra ###################################

  ## Cloudflare Warp for slow downloads
  services.cloudflare-warp.enable = true;
  # programs.kdeconnect.enable = true;

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    icu
  ];
  programs.wshowkeys = {
    enable = true;
    package = pkgs.wshowkeys.overrideAttrs {
      src = pkgs.fetchFromGitHub {
        owner = "DreamMaoMao";
        repo = "wshowkeys";
        rev = "35d70762ab9af4ea301853e79b3b925d5fe9e920"; # or latest commit
        hash = "sha256-8upkB3179A8wP5Hph0EanE0VuIxe7VsmsqzcRaOq5y0=";
      };
    };
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", MODE="0666"
  '';
}
