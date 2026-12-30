{ __findFile, inputs, ... }:
{
  den.aspects.desktop.qs = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [ quickshell ];
      };

    noctalia = {
      includes = [ <desktop/qs> ];

      nixos =
        { pkgs, ... }:
        {
          environment.systemPackages = with pkgs; [
            inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
          ];
        };
      homeManager =
        { pkgs, ... }:
        {
          imports = [
            inputs.noctalia.homeModules.default
          ];

          programs.noctalia = {
            enable = true;
            # Start Noctalia from Mango only to avoid duplicate/racy startup.
            systemd.enable = false;
            extraPackages = [
              pkgs.gpu-screen-recorder
              pkgs.slurp
            ];

            settings = {
              plugins = {
                enabled = [ "noctalia/screen_recorder" ];
                source = [
                  {
                    name = "official";
                    kind = "path";
                    location = "${inputs.noctalia-plugins}";
                    enabled = true;
                  }
                ];
              };
              plugin_settings."noctalia/screen_recorder".video_source = "region";

              battery.warning_threshold = 30;
              bluetooth.connect_when_enabled = true;
              notification.follow_focused_output = true;
              osd.follow_focused_output = true;

              calendar = {
                enabled = true;
                reminders = {
                  enabled = true;
                  use_event_reminders = true;
                  default_lead_minutes = 10;
                };
              };

              bar = {
                order = [ "main" ];
                main = {
                  position = "top";
                  capsule = false;
                  start = [
                    "control-center"
                    "bluetooth"
                    "battery"
                  ];
                  center = [ "taskbar" ];
                  end = [
                    "privacy"
                    "media"
                    "clock"
                  ];
                };
              };

              location = {
                auto_locate = false;
                address = "Jakarta, Indonesia";
              };

              idle = {
                pre_action_fade_seconds = 2.0;

                behavior = {
                  lock = {
                    timeout = 300;
                    action = "lock";
                    enabled = true;
                  };

                  "screen-off" = {
                    timeout = 360;
                    locked_timeout = 60;
                    action = "screen_off";
                    enabled = true;
                  };
                };
              };

              lockscreen = {
                enabled = true;
                dnd = true;
                lock_before_suspend = true;
              };

              shell = {
                polkit_agent = true;
                clipboard_enabled = true;
                font_family = "IoskeleyMonoTerm Nerd Font";
                time_format = "{:%H:%M}";

                launcher = {
                  app_grid = false;
                  compact = true;
                  providers = {
                    panels.global = true;
                    emoji.global = true;
                  };
                };

                window_switcher = {
                  style = "icons";
                  mru = true;
                };

                panel = {
                  transparency_mode = "solid";

                  launcher_placement = "floating";
                  launcher_position = "bottom_center";

                  control_center_placement = "floating";
                  open_near_click_control_center = true;
                };

                session = {
                  grid = false;
                  show_shortcuts = true;
                  actions = [
                    {
                      action = "lock";
                      countdown_seconds = 10.0;
                      enabled = true;
                      shortcut = "1";
                    }
                    {
                      action = "lock_and_suspend";
                      countdown_seconds = 10.0;
                      enabled = true;
                      shortcut = "2";
                    }
                    {
                      action = "hibernate";
                      countdown_seconds = 10.0;
                      enabled = true;
                      shortcut = "3";
                    }
                    {
                      action = "reboot";
                      countdown_seconds = 10.0;
                      enabled = true;
                      shortcut = "4";
                    }
                    {
                      action = "logout";
                      countdown_seconds = 10.0;
                      enabled = true;
                      shortcut = "5";
                    }
                    {
                      action = "shutdown";
                      countdown_seconds = 10.0;
                      enabled = true;
                      shortcut = "6";
                      variant = "destructive";
                    }
                  ];
                };
              };

              system.monitor.enabled = true;

              wallpaper = {
                transition = [
                  "diamond"
                  "crt"
                ];
                sync_transitions = true;
              };

              theme = {
                mode = "dark";
                source = "wallpaper";
                wallpaper_scheme = "m3-content";
              };

              widget = {
                battery = {
                  type = "battery";
                  display_mode = "glyph";
                  show_label = true;
                };
                privacy = {
                  type = "privacy";
                  hide_inactive = true;
                };
                media = {
                  type = "media";
                  circular_album_art = true;
                  rotate_album_art = true;
                  title_scroll = "while_playing";
                  max_length = 180;
                };
                clock = {
                  type = "clock";
                  format = "{:%a, %d %b  %H:%M}";
                  vertical_format = "{:%H\n%M}";
                };
                taskbar = {
                  type = "taskbar";
                  group_by_workspace = true;
                  workspace_group_content = "icons";
                  workspace_group_capsule = false;
                  minimal = true;
                  prefer_symbolic_icons = true;
                  # 20 logical pixels at the default bar scale (30 at 1.5x, 36 at 1.8x).
                  icon_scale = 1.25;
                  hide_empty_workspaces = true;
                  label_source = "id";
                  show_workspace_label = true;
                  workspace_label_placement = "inside";
                };
                cpu = {
                  type = "sysmon";
                  stat = "cpu_usage";
                };
                temp = {
                  type = "sysmon";
                  stat = "cpu_temp";
                };
                ram = {
                  type = "sysmon";
                  stat = "ram_used";
                };
              };
            };
          };
        };
    };
  };
}
