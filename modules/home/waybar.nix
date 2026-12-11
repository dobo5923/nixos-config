{ ... }:

{
  programs.waybar = {
    enable = true;

    settings = [
      {
        layer = "top";
        position = "top";
        height = 34;
        spacing = 6;
        margin-top = 8;
        margin-left = 12;
        margin-right = 12;
        "gtk-layer-shell" = true;
        "reload_style_on_change" = true;

        "modules-left" = [ "custom/launcher" "hyprland/workspaces" "hyprland/window" ];
        "modules-center" = [ "mpris" "clock" ];
        "modules-right" = [ "tray" "bluetooth" "network" "pulseaudio" "cpu" "memory" "battery" ];

        "custom/launcher" = {
          format = " ";
          tooltip = false;
          "on-click" = "fuzzel";
        };

        "hyprland/workspaces" = {
          format = "{name}";
          "on-click" = "activate";
          "all-outputs" = false;
          "sort-by-number" = true;
          "persistent-workspaces" = {
            "*" = 9;
          };
        };

        "hyprland/window" = {
          format = "{title}";
          "max-length" = 48;
          "separate-outputs" = false;
          "rewrite" = {
            ".*firefox.*" = "Firefox";
            ".*kitty.*" = "Terminal";
            ".*foot.*" = "Terminal";
            ".*zed.*" = "Zed";
            ".*dolphin.*" = "Dolphin";
            ".*jetbrains.*" = "JetBrains";
          };
        };

        mpris = {
          format = "{title} — {artist}";
          "format-paused" = "⏸ {title} — {artist}";
          "max-length" = 45;
          tooltip = false;
          "on-click" = "playerctl play-pause";
          "on-click-right" = "playerctl next";
          "on-scroll-up" = "playerctl next";
          "on-scroll-down" = "playerctl previous";
        };

        clock = {
          format = "{:%H:%M}";
          "format-alt" = "{:%A, %d %B %Y}";
          tooltip = true;
          "tooltip-format" = "<tt>{calendar}</tt>";
          calendar = {
            mode = "month";
            "mode-mon-col" = 3;
            "weeks-pos" = "right";
            "on-scroll" = 1;
            format = {
              months = "<span color='#7aa2f7'><b>{}</b></span>";
              days = "<span color='#c0caf5'><b>{}</b></span>";
              weeks = "<span color='#7dcfff'><b>W{}</b></span>";
              weekdays = "<span color='#bb9af7'><b>{}</b></span>";
              today = "<span color='#f7768e'><b><u>{}</u></b></span>";
            };
          };
        };

        tray = {
          "icon-size" = 16;
          spacing = 8;
        };

        bluetooth = {
          format = "󰂯";
          "format-disabled" = "󰂲";
          "format-off" = "󰂲";
          "format-connected" = "󰂱 {num_connections}";
          "tooltip-format" = "{controller_address} {status}\n\n{num_connections} connected";
          "on-click" = "bluetoothctl power toggle";
          "on-click-right" = "blueman-manager";
        };

        network = {
          "format-wifi" = "󰤨 {signalStrength}%";
          "format-ethernet" = "󰈀";
          "format-linked" = "󰈁";
          "format-disconnected" = "󰤭";
          "tooltip-format-wifi" = "{essid} ({signalStrength}%)\nIP: {ipaddr}\nGw: {gwaddr}";
          "tooltip-format-ethernet" = "IP: {ipaddr}";
          "on-click" = "nmcli radio wifi \"$([ $(nmcli radio wifi) = 'enabled' ] && echo off || echo on)\"";
          "on-click-right" = "kitty -e nmtui";
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          "format-muted" = "󰝟";
          "format-icons" = {
            default = [ "󰕿" "󰖀" "󰕾" ];
          };
          "scroll-step" = 5;
          "on-click" = "pactl set-sink-mute @DEFAULT_SINK@ toggle";
          "on-click-right" = "pavucontrol";
          tooltip = true;
        };

        cpu = {
          format = "󰘚 {usage}%";
          interval = 2;
          "on-click-right" = "kitty -e btop";
        };

        memory = {
          format = "󰍛 {percentage}%";
          interval = 5;
          "on-click-right" = "kitty -e btop";
        };

        battery = {
          states = {
            warning = 30;
            critical = 15;
          };
          format = "{icon} {capacity}%";
          "format-charging" = "󰂄 {capacity}%";
          "format-plugged" = "󰂄 {capacity}%";
          "format-icons" = [ "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹" ];
          interval = 30;
        };
      }
    ];

    style = ''
      @define-color bg      rgba(26, 27, 38, 0.82);
      @define-color surface #1f2335;
      @define-color surface2 #24283b;
      @define-color fg      #c0caf5;
      @define-color muted   #565f89;
      @define-color blue    #7aa2f7;
      @define-color purple  #bb9af7;
      @define-color cyan    #7dcfff;
      @define-color green   #9ece6a;
      @define-color yellow  #e0af68;
      @define-color red     #f7768e;

      * {
        border: none;
        border-radius: 0;
        font-family: "JetBrainsMono Nerd Font", "JetBrains Mono", "Font Awesome 6 Free";
        font-size: 13px;
        font-weight: 600;
        min-height: 0;
        transition: all 0.25s ease;
      }

      window#waybar {
        background: transparent;
        color: @fg;
      }

      window#waybar > box {
        background: @bg;
        border: 1px solid rgba(122, 162, 247, 0.25);
        border-radius: 14px;
        padding: 0 4px;
      }

      tooltip {
        background: @surface;
        border: 1px solid rgba(122, 162, 247, 0.35);
        border-radius: 10px;
      }

      tooltip label {
        color: @fg;
      }

      #custom-launcher,
      #window,
      #mpris,
      #clock,
      #tray,
      #bluetooth,
      #network,
      #pulseaudio,
      #cpu,
      #memory,
      #battery {
        background: @surface2;
        color: @fg;
        padding: 0 12px;
        margin: 4px 2px;
        border-radius: 10px;
      }

      #custom-launcher {
        color: @blue;
        font-size: 16px;
        padding: 0 14px 0 10px;
      }

      #window {
        color: @purple;
        background: transparent;
        padding-left: 6px;
      }

      #window.empty {
        background: transparent;
        color: transparent;
      }

      #mpris {
        color: @cyan;
        background: @surface;
      }

      #clock {
        color: @cyan;
        background: @surface;
        padding: 0 16px;
        font-weight: 700;
      }

      #workspaces {
        background: transparent;
        margin: 4px 2px;
      }

      #workspaces button {
        background: @surface2;
        color: @muted;
        padding: 0 10px;
        margin: 0 2px;
        border-radius: 8px;
        min-width: 12px;
      }

      #workspaces button:hover {
        background: @surface;
        color: @fg;
      }

      #workspaces button.active {
        background: @blue;
        color: @surface;
      }

      #workspaces button.urgent {
        background: @red;
        color: @surface;
      }

      #tray {
        padding: 0 10px;
      }

      #tray menu {
        background: @surface;
        color: @fg;
      }

      #bluetooth.connected { color: @blue; }
      #bluetooth.disabled,
      #bluetooth.off { color: @muted; }

      #network.disconnected,
      #network.disabled { color: @red; }

      #pulseaudio.muted { color: @muted; }

      #battery.charging,
      #battery.plugged { color: @green; }

      #battery.warning:not(.charging) { color: @yellow; }

      #battery.critical:not(.charging) {
        color: @red;
        animation: blink 1s linear infinite;
      }

      @keyframes blink {
        to { color: @fg; }
      }
    '';
  };
}
