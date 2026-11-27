{ config, lib, pkgs, inputs, osConfig ? null, ... }:
let
  cfg = config.my.desktop.niri;

  # `osConfig` is only set (see home-manager's nixos/common.nix specialArgs)
  # when this module runs embedded via the NixOS home-manager module. In
  # that case, default to following the NixOS-level my.desktop.niri.enable
  # so enabling the session at the system level (programs.niri.enable) also
  # brings along config.kdl and noctalia here, instead of silently leaving
  # niri running with its built-in fallback config and no shell.
  osLevelEnable = osConfig != null && (osConfig.my.desktop.niri.enable or false);
in
{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  options.my.desktop.niri.enable = lib.mkOption {
    type = lib.types.bool;
    default = osLevelEnable;
    defaultText = lib.literalExpression "osConfig.my.desktop.niri.enable or false";
    description = "niri session config (config.kdl) and the noctalia shell.";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = osConfig == null || osLevelEnable;
        message = ''
          `my.desktop.niri.enable` is set in home-manager but not at the
          NixOS level (`my.desktop.niri.enable` in configuration.nix) - the
          niri session itself won't be installed. Enable it there too.
        '';
      }
    ];

    xdg.configFile."niri/config.kdl".source = ./config.kdl;

    # config.kdl's XF86MonBrightness{Up,Down} binds spawn it.
    home.packages = [ pkgs.brightnessctl ];

    # noctalia's "alacritty" template (below) only manages
    # ~/.config/alacritty/themes/noctalia.toml (colors); the font has to be
    # set separately in the base config it's imported from.
    xdg.configFile."alacritty/alacritty.toml".text = ''
      [general]
      import = [
          "~/.config/alacritty/themes/noctalia.toml"
      ]

      [font]
      normal = { family = "JetBrainsMono Nerd Font Mono" }

      [window]
      decorations = "None" # niri has no server-side title bar; drop Alacritty's own CSD one too
    '';

    programs.noctalia = {
      enable = true;
      settings = {
        # This may also be a string or path to a .toml file.
        theme = {
          mode = "dark";
          source = "community";
          builtin = "Gruvbox";
          community_palette = "Gruvbox Material Medium";
          wallpaper_scheme = "m3-content";
          templates = {
            builtin_ids = [ "alacritty" "btop" "gtk3" "gtk4" "niri" "qt" ];
            community_ids = [ "fuzzel" "zellij" "tmux" ];
          };
        };

        wallpaper = {
          enabled = true;
        };

        idle = {
          behavior_order = [ "lock" "screen-off" "lock-and-suspend" ];
          behavior = {
            lock = {
              action = "lock";
              enabled = true;
              timeout = 600.0;
            };
            "screen-off" = {
              action = "screen_off";
              enabled = true;
              timeout = 660.0;
            };
            "lock-and-suspend" = {
              action = "lock_and_suspend";
              enabled = false;
              timeout = 900.0;
            };
          };
        };

        shell = {
          polkit_colorize_icons = true;
          screen_time_colorize_icons = true;
          launcher.colorize_icons = true;
          window_switcher.colorize_icons = true;
        };
        audio.colorize_icons = true;
        notification.colorize_icons = true;

        control_center = {
          hidden_tabs = [ "media" "audio" "weather" ];
          shortcuts = [
            { type = "wifi"; }
            { type = "bluetooth"; }
            { type = "caffeine"; }
            { type = "notification"; }
            { type = "dark_mode"; }
            { type = "power_profile"; }
          ];
          calendar.show_week_numbers = true;
        };

        location.auto_locate = true;

        lockscreen = {
          grace_period_seconds = 3;
          transition = [ "fade" ];
        };

        widget.workspaces = {
          label_source = "name";
          max_label_chars = 10;
          colorize_icons = true;
        };
        widget.taskbar.colorize_icons = true;
        widget.tray.colorize_icons = true;
        widget.active_window.colorize_icons = true;

        widget.wallhaven.type = "noctalia/wallhaven:wallhaven";
        widget.mirror_2.type = "elijaharch/wl-screen-mirror:mirror";
        widget."rebuild-age".type = "jtraue/rebuild-age:rebuild-age";
        widget.widget_2.type = "liamwh/emoji-picker:widget";
        widget.date.format = "W{:%V %Y-%m-%d %H:%M}";
        widget.media.enabled = false;

        widget.spacer_2.type = "spacer";
        widget.spacer_3 = {
          type = "spacer";
          enabled = false;
        };
        widget.spacer_4.type = "spacer";
        widget.spacer_5.type = "spacer";
        widget.spacer_6.type = "spacer";
        widget.spacer_7.type = "spacer";

        bar.default = {
          start = [ "launcher" "workspaces" "spacer_2" "wallpaper" "wallhaven" "spacer_3" "screenshot" "widget_2" "mirror_2" ];
          capsule_group = [
            {
              id = "g1";
              members = [ "brightness" ];
              fill = "surface_container";
              padding = 6.0;
              opacity = 1.0;
              accordion = false;
              accordion_direction = "end";
              enabled = true;
            }
          ];
          end = [
            "media"
            "tray"
            "spacer_7"
            "notifications"
            "clipboard"
            "spacer_6"
            "network"
            "bluetooth"
            "volume"
            "group:g1"
            "rebuild-age"
            "battery"
            "spacer_5"
            "date"
            "spacer_4"
            "control-center"
            "session"
          ];
        };

        dock = {
          colorize_icons = true;
          enabled = true;
          reserve_space = false;
          smart_auto_hide = true;
        };

        plugins.enabled = [ "raycursive/niri-displays" "noctalia/wallhaven" "elijaharch/wl-screen-mirror" "liamwh/emoji-picker" "jtraue/rebuild-age" ];
        # Declaring any source replaces Noctalia's built-in list, so official and community must be restated.
        plugins.source = [
          {
            name = "official";
            kind = "git";
            location = "https://github.com/noctalia-dev/official-plugins";
            enabled = true;
          }
          {
            name = "community";
            kind = "git";
            location = "https://github.com/noctalia-dev/community-plugins";
            enabled = true;
          }
          {
            name = "nix";
            kind = "path";
            location = "${./noctalia-plugins}";
            enabled = true;
          }
        ];
      };
    };
  };
}
