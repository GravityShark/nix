{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    inputs.niri.homeModules.config
    inputs.niri.homeModules.stylix
  ];
  options = {
    desktop.niri.enable = lib.mkEnableOption "enables niri";
  };

  config = lib.mkIf config.desktop.niri.enable {
    services = {
      kanshi = {
        enable = true;
        settings = [
          {
            profile.name = "docked";
            profile.outputs = [
              {
                criteria = "eDP-1";
                status = "disable";
                # status = "enable";
                # position = "-1920,0";
              }
              {
                criteria = "HDMI-A-2";
                mode = "--custom 1366x768@84.602Hz";
                position = "0,0";
              }
            ];
          }
          {
            profile.name = "undocked";
            profile.outputs = [
              {
                criteria = "eDP-1";
                status = "enable";
                position = "0,0";
              }
            ];
          }
        ];
      };
      polkit-gnome.enable = lib.mkIf (!config.desktop.noctalia.enable) true;
      wl-clip-persist = lib.mkIf (!config.desktop.noctalia.enable) {
        enable = true;
        clipboardType = "both";
      };
    };

    stylix.targets.niri.enable = config.desktop.stylix.enable;
    nixpkgs.overlays = [ inputs.niri.overlays.niri ];
    programs.niri.package = pkgs.niri-unstable;

    # NOTE: I kinda want to remove nirius at some point, replace it with a much more minimal version that doesn't require a server
    home.packages = with pkgs; [
      nirius
      brightnessctl
    ];

    # https://niri-wm.github.io/niri/Configuration
    # https://github.com/sodiboo/niri-flake/blob/main/docs.md
    programs.niri.settings = {
      outputs."eDP-1".enable = true;
      outputs."HDMI-A-2".enable = true;
      outputs."HDMI-A-2".focus-at-startup = true;
      layer-rules = [
        (lib.mkIf config.desktop.noctalia.enable {
          matches = [ { namespace = "^noctalia-backdrop"; } ];
          place-within-backdrop = true;
        })
        {
          matches = [ { namespace = "^notifications$"; } ];
          block-out-from = "screen-capture";
          # NOTE: upcoming kind="hide" you should add
        }
      ];

      layout = {
        gaps = 5;
        # struts = {
        #   right = 11;
        # };
        background-color = "transparent";
        always-center-single-column = true;
        preset-column-widths = [
          { proportion = 0.5; }
          { proportion = 2. / 3.; }
          { proportion = 0.9; }
          # { proportion = 1. / 3.; }
        ];
        default-column-width.proportion = 0.5;
        border = {
          enable = true;
          width = 3;
        };
        tab-indicator = with config.lib.stylix.colors.withHashtag; {
          width = 10;
          corner-radius = 2;
          active.color = lib.mkIf config.desktop.stylix.enable base0B;
          inactive.color = lib.mkIf config.desktop.stylix.enable base00;
          urgent.color = lib.mkIf config.desktop.stylix.enable base08;
        };
      };
      hotkey-overlay.skip-at-startup = true;
      prefer-no-csd = true;
      screenshot-path = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
      overview = {
        backdrop-color = lib.mkIf config.desktop.stylix.enable config.lib.stylix.colors.withHashtag.base01;
        workspace-shadow.enable = false;
      };
      animations = {
        workspace-switch.enable = false;
        slowdown = 0.5;
      };

      workspaces = {
        "1" = {
          name = "terminal";
          open-on-output = "HDMI-A-2";
        };
        "2" = {
          name = "browser";
          open-on-output = "HDMI-A-2";
        };
        "3" = {
          name = "notes";
          open-on-output = "HDMI-A-2";
        };
        "4" = {
          name = "music";
          open-on-output = "HDMI-A-2";
        };
        "5" = {
          name = "chats";
          open-on-output = "HDMI-A-2";
        };
      };
      spawn-at-startup = [
        { argv = [ "niriusd" ]; }
        { argv = [ "super-productivity" ]; }
        (lib.mkIf config.desktop.noctalia.enable { argv = [ "noctalia" ]; })
        (lib.mkIf config.desktop.noctalia.enable { argv = [ "noctalia-performance" ]; })
      ];
      window-rules = [
        {
          geometry-corner-radius = {
            bottom-left = 2.;
            bottom-right = 2.;
            top-left = 2.;
            top-right = 2.;
          };
          clip-to-geometry = true;
          open-focused = true;
        }
        {
          matches = [
            { app-id = "^waywall$"; }
          ];
          open-fullscreen = true;
        }
        {
          matches = [
            {
              app-id = "firefox$";
              title = "^Picture-in-Picture";
            }
          ];
          open-floating = true;
        }
        {
          matches = [
            { app-id = "^org\\.keepassxc\\.KeePassXC$"; }
            { app-id = "^org\\.gnome\\.World\\.Secrets$"; }
          ];
          block-out-from = "screen-capture";
        }
        {
          matches = [
            { app-id = "^com\\.mitchellh\\.ghostty$"; }
          ];
          open-on-workspace = "terminal";
          default-column-width.proportion = 2. / 3.;
        }
        {
          matches = [
            { app-id = "^zen.*$"; }
          ];
          open-on-workspace = "browser";
          open-maximized = true;
        }
        {
          matches = [
            { app-id = "^superproductivity$"; }
          ];
          open-on-workspace = "notes";
          open-maximized = true;
        }
        {
          matches = [
            { app-id = "^com\\.github\\.th-ch\\.youtube-music$"; }
          ];
          open-on-workspace = "music";
          default-column-width.proportion = 2. / 3.;
        }
        {
          matches = [
            { app-id = "^discord$"; }
            { app-id = "^vesktop$"; }
            { app-id = "^caprine$"; }
          ];
          open-on-workspace = "chats";
          default-column-width.proportion = 2. / 3.;
        }
        {
          matches = [
            {
              app-id = "^org\\.gnome\\.Nautilus$";
              # is-floating = true;
            }
          ];
          open-floating = true;
          default-column-width.proportion = 0.6;
          default-window-height.proportion = 0.7;
        }
        {
          matches = [ { app-id = "^NBTrackr-imgpin\\.py$"; } ];

          open-focused = false;
          tiled-state = true;
          default-floating-position = {
            x = 0;
            y = 0;
            relative-to = "top-left";
          };
          border.enable = false;
        }
        {
          matches = [ { title = "^woomer$"; } ];
          open-floating = true;
          # block-out-from = null;
          # open-fullscreen = true;
        }
        (lib.mkIf config.desktop.noctalia.enable {
          matches = [ { app-id = "dev.noctalia.Noctalia"; } ];
          open-floating = true;
          default-column-width = {
            fixed = 1080;
          };
          default-window-height = {
            fixed = 920;
          };
        })
      ];
      debug = {
        ignore-drm-device = "/dev/dri/card0";
        # force-tearing = [ ];
        honor-xdg-activation-with-invalid-serial = lib.mkIf config.desktop.noctalia.enable [ ];
      };
      input = {
        keyboard = {
          repeat-rate = 0;
        };
        touchpad = {
          click-method = "clickfinger";
          natural-scroll = true;
          accel-speed = 0.67;
          accel-profile = "flat";
          scroll-method = "two-finger";
        };
        mouse = {
          natural-scroll = true;
          accel-speed = -0.89;
          accel-profile = "flat";
          scroll-method = "on-button-down";
        };
        focus-follows-mouse.max-scroll-amount = "0%";
      };

      environment = {
        QT_QPA_PLATFORM = "wayland;xcb";
        GDK_BACKEND = "wayland";
        SDL_VIDEODRIVER = "wayland";
        CLUTTER_BACKEND = "wayland";
        ELECTRON_OZONE_PLATFORM_HINT = "wayland";
        NIXOS_OZONE_WL = "1";
        MOZ_ENABLE_WAYLAND = "1";
      };
      binds = {
        "Mod+Shift+Slash".action.show-hotkey-overlay = [ ];
        "Mod+T" = {
          hotkey-overlay.title = "Open terminal";
          repeat = false;
          action.spawn = [
            "nirius"
            "focus-or-spawn"
            "--app-id"
            "com.mitchellh.ghostty"
            "ghostty"
          ];
        };
        "Mod+Ctrl+T" = {
          hotkey-overlay.title = "Move terminal";
          repeat = false;
          action.spawn = [
            "nirius"
            "move-to-current-workspace-or-spawn"
            "--app-id"
            "com.mitchellh.ghostty"
            "--focus"
            "ghostty"
          ];
        };
        "Mod+B" = {
          hotkey-overlay.title = "Open browser";
          repeat = false;
          action.spawn = [
            "nirius"
            "focus-or-spawn"
            "--app-id"
            "zen"
            "zen-beta"
          ];
        };
        "Mod+Ctrl+B" = {
          hotkey-overlay.title = "Move terminal";
          repeat = false;
          action.spawn = [
            "nirius"
            "move-to-current-workspace-or-spawn"
            "--app-id"
            "zen"
            "--focus"
            "zen"
          ];
        };
        "Mod+U" = {
          hotkey-overlay.title = "Open music";
          repeat = false;
          action.spawn = [
            "nirius"
            "focus-or-spawn"
            "--app-id"
            "com.github.th_ch.youtube_music"
            "pear-desktop"
          ];
        };
        "Mod+Ctrl+U" = {
          hotkey-overlay.title = "Move music";
          repeat = false;
          action.spawn = [
            "nirius"
            "move-to-current-workspace-or-spawn"
            "--app-id"
            "com.github.th_ch.youtube_music"
            "--focus"
            "pear-desktop"
          ];
        };
        "Mod+D" = {
          hotkey-overlay.title = "Open Discord";
          repeat = false;
          action.spawn = [
            "nirius"
            "focus-or-spawn"
            "--app-id"
            "discord"
            "discordcanary"
          ];
        };
        "Mod+Ctrl+D" = {
          hotkey-overlay.title = "Move Discord";
          repeat = false;
          action.spawn = [
            "nirius"
            "move-to-current-workspace-or-spawn"
            "--app-id"
            "discord"
            "discordcanary"
          ];
        };
        "Mod+M" = {
          hotkey-overlay.title = "Open Messenger";
          repeat = false;
          action.spawn = [
            "nirius"
            "focus-or-spawn"
            "--app-id"
            "Caprine"
            "caprine"
          ];
        };
        "Mod+Ctrl+M" = {
          hotkey-overlay.title = "Move Messenger";
          repeat = false;
          action.spawn = [
            "nirius"
            "move-to-current-workspace-or-spawn"
            "--app-id"
            "Caprine"
            "caprine"
          ];
        };
        "Mod+S" = {
          hotkey-overlay.title = "Open Super Productivity";
          repeat = false;
          action.spawn = [
            "nirius"
            "focus-or-spawn"
            "--app-id"
            "superProductivity"
            "super-productivity"
          ];
        };
        "Mod+Ctrl+S" = {
          hotkey-overlay.title = "Move Super Productivity";
          repeat = false;
          action.spawn = [
            "nirius"
            "move-to-current-workspace-or-spawn"
            "--app-id"
            "superProductivity"
            "super-productivity"
          ];
        };
        "Mod+K" = {
          hotkey-overlay.title = "Open KeepassXC";
          repeat = false;
          action.spawn = [
            "nirius"
            "focus-or-spawn"
            "--app-id"
            "org.keepassxc.KeePassXC"
            "keepassxc"
          ];
        };
        "Ctrl+Escape" = lib.mkIf config.desktop.noctalia.enable {
          hotkey-overlay.title = "Open launcher";
          repeat = false;
          action.spawn = [
            "noctalia"
            "msg"
            "panel-toggle"
            "launcher"
          ];
        };
        "XF86AudioRaiseVolume" = {
          allow-when-locked = true;
          action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+ -l 1.5";
        };
        "XF86AudioLowerVolume" = {
          allow-when-locked = true;
          action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-";
        };
        "XF86AudioMute" = {
          allow-when-locked = true;
          action.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };
        "XF86AudioMicMute" = {
          allow-when-locked = true;
          action.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        };
        "XF86AudioPlay" = lib.mkIf config.desktop.noctalia.enable {
          allow-when-locked = true;
          action.spawn = [
            "noctalia"
            "msg"
            "media"
            "toggle"
          ];
        };
        "XF86AudioPrev" = lib.mkIf config.desktop.noctalia.enable {
          allow-when-locked = true;
          action.spawn = [
            "noctalia"
            "msg"
            "media"
            "previous"
          ];
        };
        "XF86AudioNext" = lib.mkIf config.desktop.noctalia.enable {
          allow-when-locked = true;
          action.spawn = [
            "noctalia"
            "msg"
            "media"
            "next"
          ];
        };
        "XF86MonBrightnessUp" = {
          allow-when-locked = true;
          action.spawn = [
            "brightnessctl"
            "--class=backlight"
            "--exponent=5"
            "-n"
            "set"
            "+2%"
          ];
        };
        "XF86MonBrightnessDown" = {
          allow-when-locked = true;
          action.spawn = [
            "brightnessctl"
            "--class=backlight"
            "--exponent=5"
            "-n"
            "set"
            "2%-"
          ];
        };
        "Mod+Q" = lib.mkIf config.desktop.noctalia.enable {
          hotkey-overlay.title = "Open the session menu";
          repeat = false;
          action.spawn = [
            "noctalia"
            "msg"
            "panel-toggle"
            "session"
          ];
        };
        "Mod+Shift+Q" = {
          hotkey-overlay.title = "Power off monitors";
          action.power-off-monitors = [ ];
        };
        "Mod+Ctrl+Q" = {
          hotkey-overlay.title = "Exit niri";
          repeat = false;
          action.quit = [
          ];
        };
        "Mod+I" = lib.mkIf config.desktop.noctalia.enable {
          hotkey-overlay.title = "Inhibit idle";
          repeat = false;
          action.spawn = [
            "noctalia"
            "msg"
            "caffeine-toggle"
          ];
        };
        "Mod+O" = {
          hotkey-overlay.title = "Toggle overview";
          repeat = false;
          action.toggle-overview = [ ];
        };
        "Mod+P" = lib.mkIf config.desktop.noctalia.enable {
          hotkey-overlay.title = "Cycle power profiles";
          repeat = false;
          action.spawn = [
            "noctalia"
            "msg"
            "power-cycle"
          ];
        };
        "Mod+W" = {
          repeat = false;
          action.close-window = [ ];
        };

        "Mod+Left".action.focus-column-left = [ ];
        "Mod+Down".action.focus-window-down = [ ];
        "Mod+Up".action.focus-window-up = [ ];
        "Mod+Right".action.focus-column-right = [ ];
        "Mod+Ctrl+Left".action.move-column-left = [ ];
        "Mod+Ctrl+Down".action.move-window-down = [ ];
        "Mod+Ctrl+Up".action.move-window-up = [ ];
        "Mod+Ctrl+Right".action.move-column-right = [ ];

        "Mod+Home".action.focus-column-first = [ ];
        "Mod+End".action.focus-column-last = [ ];
        "Mod+Ctrl+Home".action.move-column-to-first = [ ];
        "Mod+Ctrl+End".action.move-column-to-last = [ ];

        "Mod+Alt+Left".action.focus-monitor-left = [ ];
        "Mod+Alt+Down".action.focus-monitor-down = [ ];
        "Mod+Alt+Up".action.focus-monitor-up = [ ];
        "Mod+Alt+Right".action.focus-monitor-right = [ ];
        "Mod+Alt+Ctrl+Left".action.move-column-to-monitor-left = [ ];
        "Mod+Alt+Ctrl+Down".action.move-column-to-monitor-down = [ ];
        "Mod+Alt+Ctrl+Up".action.move-column-to-monitor-up = [ ];
        "Mod+Alt+Ctrl+Right".action.move-column-to-monitor-right = [ ];

        "Mod+Page_Down".action.focus-workspace-down = [ ];
        "Mod+Page_Up".action.focus-workspace-up = [ ];
        "Mod+Ctrl+Page_Down".action.move-column-to-workspace-down = [ ];
        "Mod+Ctrl+Page_Up".action.move-column-to-workspace-up = [ ];
        "Mod+Shift+Page_Down".action.move-workspace-down = [ ];
        "Mod+Shift+Page_Up".action.move-workspace-up = [ ];

        # "Mod+WheelScrollRight".action.focus-column-right = [ ];
        # "Mod+WheelScrollLeft".action.focus-column-left = [ ];
        # "Mod+Ctrl+WheelScrollRight".action.move-column-right = [ ];
        # "Mod+Ctrl+WheelScrollLeft".action.move-column-left = [ ];
        "Mod+WheelScrollDown".action.focus-column-right = [ ];
        "Mod+WheelScrollUp".action.focus-column-left = [ ];
        "Mod+Ctrl+WheelScrollDown".action.move-column-right = [ ];
        "Mod+Ctrl+WheelScrollUp".action.move-column-left = [ ];
        "Mod+Shift+WheelScrollDown".action.focus-workspace-down = [ ];
        "Mod+Shift+WheelScrollUp".action.focus-workspace-up = [ ];
        "Mod+Shift+Ctrl+WheelScrollDown".action.move-column-to-workspace-down = [ ];
        "Mod+Shift+Ctrl+WheelScrollUp".action.move-column-to-workspace-up = [ ];

        "Mod+1".action.focus-workspace = [ 1 ];
        "Mod+2".action.focus-workspace = [ 2 ];
        "Mod+3".action.focus-workspace = [ 3 ];
        "Mod+4".action.focus-workspace = [ 4 ];
        "Mod+5".action.focus-workspace = [ 5 ];
        "Mod+6".action.focus-workspace = [ 6 ];
        "Mod+7".action.focus-workspace = [ 7 ];
        "Mod+8".action.focus-workspace = [ 8 ];
        "Mod+9".action.focus-workspace = [ 9 ];
        "Mod+0".action.focus-workspace = [ 10 ];
        "Mod+Ctrl+1".action.move-column-to-workspace = [ 1 ];
        "Mod+Ctrl+2".action.move-column-to-workspace = [ 2 ];
        "Mod+Ctrl+3".action.move-column-to-workspace = [ 3 ];
        "Mod+Ctrl+4".action.move-column-to-workspace = [ 4 ];
        "Mod+Ctrl+5".action.move-column-to-workspace = [ 5 ];
        "Mod+Ctrl+6".action.move-column-to-workspace = [ 6 ];
        "Mod+Ctrl+7".action.move-column-to-workspace = [ 7 ];
        "Mod+Ctrl+8".action.move-column-to-workspace = [ 8 ];
        "Mod+Ctrl+9".action.move-column-to-workspace = [ 9 ];
        "Mod+Ctrl+0".action.move-column-to-workspace = [ 10 ];

        "Mod+Shift+Left".action.consume-or-expel-window-left = [ ];
        "Mod+Shift+Right".action.consume-or-expel-window-right = [ ];
        "Mod+Comma".action.consume-window-into-column = [ ];
        "Mod+Period".action.expel-window-from-column = [ ];

        "Mod+R".action.switch-preset-column-width = [ ];
        "Mod+Shift+R".action.switch-preset-window-height = [ ];
        "Mod+Ctrl+R".action.reset-window-height = [ ];
        "Mod+Ctrl+F".action.maximize-window-to-edges = [ ];
        "Mod+F".action.maximize-column = [ ];
        "Mod+Shift+F".action.fullscreen-window = [ ];

        "Mod+C".action.center-column = [ ];
        "Mod+Ctrl+C".action.center-visible-columns = [ ];

        "Mod+Minus".action.set-column-width = [ "-10%" ];
        "Mod+Equal".action.set-column-width = [ "+10%" ];
        "Mod+Shift+Minus".action.set-window-height = [ "-10%" ];
        "Mod+Shift+Equal".action.set-window-height = [ "+10%" ];

        "Mod+V".action.toggle-window-floating = [ ];
        "Mod+Shift+V".action.switch-focus-between-floating-and-tiling = [ ];
        "Mod+Ctrl+V".action.toggle-column-tabbed-display = [ ];

        "Print".action.screenshot = [ ];
        "Shift+Print".action.screenshot-screen = [ ];
        "Alt+Print".action.spawn = [ "ocr" ];
        "Ctrl+Print" = lib.mkIf config.desktop.noctalia.enable {
          hotkey-overlay.title = "Night light toggle";
          repeat = false;
          action.spawn = [
            "noctalia"
            "msg"
            "screenshot-annotate"
          ];
        };
        "Mod+Z".action.spawn = [ "${pkgs.woomer}/bin/woomer" ];

        "Mod+N" = lib.mkIf config.desktop.noctalia.enable {
          hotkey-overlay.title = "Night light toggle";
          repeat = false;
          action.spawn = [
            "noctalia"
            "msg"
            "nightlight-toggle"
          ];
        };

        "Mod+Escape" = {
          allow-inhibiting = false;
          action.toggle-keyboard-shortcuts-inhibit = [ ];
        };
      };
    };
  };
}
