{
  config,
  lib,
  pkgs,
  ...
}:

{
  options = {
    apps.obs.enable = lib.mkEnableOption "enables obs";
  };
  config = lib.mkIf config.apps.obs.enable {
    programs.obs-studio = {
      enable = true;
      package = (
        pkgs.obs-studio.override {
          cudaSupport = true;
        }
      );
      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-backgroundremoval
        obs-pipewire-audio-capture
        # obs-vaapi # optional AMD hardware acceleration
        obs-gstreamer
        obs-vkcapture
      ];
    };
  };
}
