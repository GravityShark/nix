{ lib, config, ... }:

{
  options = {
    service.pipewire.enable = lib.mkEnableOption "enables pipewire";
  };
  config = lib.mkIf config.service.pipewire.enable {
    # Enable sound with pipewire.
    # services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
      extraConfig.pipewire."99-virtual-mic" = {
        "context.modules" = [
          {
            name = "libpipewire-module-loopback";
            args = {
              "node.description" = "Virtual Mic";
              "audio.rate" = 48000;
              "audio.channels" = 1;
              "audio.position" = [ "MONO" ];
              "capture.props" = {
                "node.name" = "virtual_out";
                "media.class" = "Audio/Sink";
              };
              "playback.props" = {
                "node.name" = "virtual_mic";
                "media.class" = "Audio/Source";
              };
            };
          }
        ];
      };
    };

    # services.pipewire.extraConfig.pipewire."92-low-latency" = {
    #   "context.properties" = {
    #     "default.clock.rate" = 48000;
    #     "default.clock.quantum" = 32;
    #     "default.clock.min-quantum" = 32;
    #     "default.clock.max-quantum" = 32;
    #   };
    # };
  };
}
