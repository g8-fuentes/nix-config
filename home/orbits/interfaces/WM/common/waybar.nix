{ pkgs, config, ... }:
{
  programs.waybar = {
    enable = true;
    package = pkgs.waybar;
    systemd.enable = true;
    settings = [
      {
        fixed-center = true;
        name = "top";
        layer = "top";
        position = "top";
        exclusive = true;
        modules-left = [ "hyprland/workspaces" ];
        modules-center = [ ];
        modules-right = [
          "disk"
          "cpu"
          "memory"
          "temperature"
          "hyprland/language"
          "keyboard-state"
          "network"
          "pulseaudio"
          "backlight"
          "battery"
          "tray"
          "clock"
        ];
        "hyprland/workspaces" = {
          "all-outputs" = true;
          "active-only" = false;
          "on-scroll-up" = "hyprctl dispatch workspace e+1";
          "on-scroll-down" = "hyprctl dispatch workspace e-1";
          "on-click" = "activate";
          "format" = "{icon}";
          "format-icons" = {
            "1" = "<span font='16' rise='1000'>󰯬</span>";
            "2" = "<span font='16' rise='1000'>󰯯</span>";
            "3" = "<span font='16' rise='1000'>󰯲</span>";
            "4" = "<span font='16' rise='1000'>󰯵</span>";
            "5" = "<span font='16' rise='1000'>󰯸</span>";
            "6" = "<span font='16' rise='1000'>󰯻</span>";
            "7" = "<span font='16' rise='1000'>󰯾</span>";
            "8" = "<span font='16' rise='1000'>󰰁</span>";
            "9" = "<span font='16' rise='1000'>󰰄</span>";
            "urgent" = "";
            "default" = "";
          };
          "persistent-workspaces" = {
            "*" = 9;
          };
        };
        "hyprland/language" = {
          "format" = "{short} {variant}";
        };
        "keyboard-state" = {
          "numlock" = true;
          "capslock" = true;
          "format" = "{icon}{name}";
          "format-icons" = {
            "locked" = " ";
            "unlocked" = " ";
          };
        };
        "tray" = {
          "icon-size" = 16;
          "spacing" = 10;
        };
        "clock" = {
          "timezone" = "America/Sao_Paulo";
          "format" = "{:%H:%M:%S}";
          interval = 1;
          tooltip = true;
          "tooltip-format" = "{:%d/%m/%Y}";
          "format-alt" = "{:%d-%m-%y}";
        };
        "disk" = {
          "interval" = 30;
          "format" = " {percentage_used}%";
          "path" = "/";
        };
        "cpu" = {
          interval = 2;
          "format" = " {usage}%";
          "tooltip" = true;
        };
        "memory" = {
          "format" = "󰟁 {}%";
        };
        "temperature" = {
          "thermal-zone" = 0;
          "critical-threshold" = 80;
          "format-critical" = "{icon} {temperatureC}°C";
          "format" = "{icon} {temperatureC}°C";
          "format-icons" = [
            ""
            ""
            ""
          ];
        };
        "backlight" = {
          "format" = "{icon} {percent}%";
          "format-icons" = [
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
          ];
        };
        "battery" = {
          "states" = {
            "good" = 100;
            "warning" = 30;
            "critical" = 15;
          };
          "format" = "{icon} {capacity}%";
          "format-charging" = " {capacity}%";
          "format-plugged" = " {capacity}%";
          "format-alt" = "{time} {icon}";
          "format-good" = "{icon} {capacity}%";
          "format-full" = "{icon} {capacity}%";
          "format-icons" = [
            " "
            " "
            " "
            " "
            " "
          ];
        };
        "network" = {
          "format-wifi" = "  {essid}";
          "format-ethernet" = "󱂇 Connected";
          "tooltip-format" = "{ifname} via {gwaddr}";
          "format-linked" = "{ifname} (No IP)";
          "format-disconnected" = "󰅛 Disconnected";
          "format-alt" = "{essid} - {signalStrength}%";
        };
        "pulseaudio" = {
          "scroll-step" = 1;
          "format" = "{icon} {volume}%";
          "format-bluetooth" = "󰋋 {volume}%";
          "format-bluetooth-muted" = "󰟎 {volume}%";
          "format-muted" = "󰖁 {volume}%";
          "format-source" = "";
          "format-source-muted" = "";
          "format-icons" = {
            "headphone" = "󰋋";
            "hands-free" = "";
            "headset" = "";
            "phone" = "";
            "portable" = "";
            "car" = "";
            "default" = [
              ""
              " "
              " "
            ];
          };
          "on-click" = "kitty -e pulsemixer";
        };
      }
    ];
    style = ''
      * {
          font-family: ${config.stylix.fonts.monospace.name};
          font-weight: bold;
          font-size: 12px;
      }

      window#waybar {
          /* semi-transparente; o blur fica a cargo do layerrule do hyprland */
          background: alpha(#${config.lib.stylix.colors.base00}, 0.78);
          color: #${config.lib.stylix.colors.base0C};
          border-radius: 0px;
      }

      #cpu,
      #memory,
      #disk,
      #temperature,
      #keyboard-state,
      #clock,
      #battery,
      #pulseaudio,
      #network,
      #backlight {
        padding: 4px 6px;
        margin: 4px 2px;
      }

      #workspaces {
          margin: 0 4px;
      }

      #workspaces button {
        color: #${config.lib.stylix.colors.base0D};
        background-color: transparent;
        padding: 0 4px;
        margin: 0 2px;
        border-radius: 0px;

      }

      #workspaces button.active {
        color: #${config.lib.stylix.colors.base0A};
        background-color: transparent;
        font-weight: bold;
        box-shadow: none;
        text-shadow: none;
      }

      #workspaces button.focused {
        color: #${config.lib.stylix.colors.base00};
        background-color: transparent;
      }

      #workspaces button.urgent {
        color: #${config.lib.stylix.colors.base00};
        background: #${config.lib.stylix.colors.base08};
      }

      #workspaces button:hover {
        background-color: transparent;
        color: #${config.lib.stylix.colors.base05};
      }

      #disk {
        color: #${config.lib.stylix.colors.base05};
      }

      #cpu {
        color: #${config.lib.stylix.colors.base05};
      }

      #memory {
        color: #${config.lib.stylix.colors.base05};
      }

      #temperature {
        color: #${config.lib.stylix.colors.base0B};
      }

      #keyboard-state {
        color: #${config.lib.stylix.colors.base0D};
      }

      #backlight {
        color: #${config.lib.stylix.colors.base0C};
      }

      #network {
        color: #${config.lib.stylix.colors.base09};
      }

      #pulseaudio {
        color: #${config.lib.stylix.colors.base0E};
      }

      #battery {
        color: #${config.lib.stylix.colors.base0A};
      }

      #clock {
        color: #${config.lib.stylix.colors.base0C};
        margin-right: 12px;
      }
    '';
  };
}
