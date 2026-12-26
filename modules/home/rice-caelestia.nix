{ pkgs, ... }:

let
  # Caelestia-style festive rice on driftwm:
  #  - visuals: Quickshell overlay (pure QML, no compilation): wallpaper, widgets,
  #    snow, Christmas lights, corner dock/tray, fuzzel launcher.
  #  - WM: driftwm with the same keybindings/settings as the main config,
  #    but its own DRIFTWM_CONFIG (~/.config/rice-caelestia/driftwm.toml).
  toml = pkgs.formats.toml { };

  caelestia-launcher = pkgs.writeShellScriptBin "caelestia-launcher" ''
    exec ${pkgs.fuzzel}/bin/fuzzel --config "$HOME/.config/rice-caelestia/fuzzel.ini" "$@"
  '';

  caelestia-shot = pkgs.writeShellScriptBin "caelestia-shot" ''
    set -eu
    dir="$HOME/Pictures/Screenshots"
    mkdir -p "$dir"
    file="$dir/$(date '+Screenshot from %Y-%m-%d %H-%M-%S.png')"
    case "''${1:-region}" in
      region) ${pkgs.grim}/bin/grim -g "$(${pkgs.slurp}/bin/slurp -d)" "$file" ;;
      screen) ${pkgs.grim}/bin/grim "$file" ;;
      window) driftwm msg screenshot window -o - > "$file" ;;
      *) echo "usage: caelestia-shot [region|screen|window]" >&2; exit 1 ;;
    esac
    ${pkgs.wl-clipboard}/bin/wl-copy < "$file"
    ${pkgs.libnotify}/bin/notify-send -a caelestia-shot "Скриншот сохранён" "$file" || true
  '';

  caelestia-powermenu = pkgs.writeShellScriptBin "caelestia-powermenu" ''
    choice="$(printf '⏻  Выключить\n󰜉  Перезагрузить\n󰒲  Сон\n󰗽  Выйти\n󰌾  Блокировка' \
      | ${pkgs.fuzzel}/bin/fuzzel --config "$HOME/.config/rice-caelestia/fuzzel.ini" \
          --dmenu --prompt '  ' --width 20 --lines 5)"
    case "$choice" in
      *Выключить) systemctl poweroff ;;
      *Перезагрузить) systemctl reboot ;;
      *Сон) systemctl suspend ;;
      *Выйти) driftwm msg action quit ;;
      *Блокировка) ${pkgs.swaylock}/bin/swaylock -f -c 2a2145 ;;
    esac
  '';

  driftwmSettings = {
    mod_key = "super";
    focus_follows_mouse = false;
    focus_placement = "center";
    window_placement = "auto";

    autostart = [
      "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"
      # Caelestia-style Quickshell overlay (wallpaper, widgets, snow, lights, corner dock/tray)
      "qs -c caelestia-drift"
    ];

    session = {
      suspend_on_close = false;
      restore_windows = true;
      restore_camera = true;
      restore_bookmarks = true;
    };

    env = {
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
      MOZ_ENABLE_WAYLAND = "1";
      QT_QPA_PLATFORM = "wayland;xcb";
      LAUNCHER = "${caelestia-launcher}/bin/caelestia-launcher";
    };

    input.keyboard = {
      layout = "us,ru";
      variant = ",";
      layout_independent = true;
      num_lock = true;
      repeat_rate = 30;
      repeat_delay = 250;
    };

    input.trackpad = {
      tap_to_click = true;
      natural_scroll = true;
      tap_and_drag = true;
      accel_speed = 0.2;
      accel_profile = "flat";
      disable_while_typing = true;
    };

    input.mouse = {
      accel_speed = 0.0;
      accel_profile = "flat";
    };

    cursor = {
      theme = "Bibata-Modern-Ice";
      size = 24;
      inactive_opacity = 0.4;
    };

    navigation = {
      trackpad_speed = 1.5;
      mouse_speed = 1.0;
      drift = 0.5;
      camera_speed = 0.28;
      auto_navigate_on_close = true;
      auto_navigate_on_click = true;
      pan_step = 120.0;
      nudge_step = 24;
      resize_step = 24;
    };

    zoom = {
      step = 1.1;
      fit_padding = 64.0;
      reset_on_activation = true;
    };

    snap = {
      enabled = true;
      gap = 14.0;
      outer_gap = 14.0;
      distance = 26.0;
      break_force = 36.0;
      corners = true;
      centers = true;
    };

    # Lavender glass theme, matching the Caelestia cards
    decorations = {
      bg_color = "#2a2145";
      fg_color = "#f3edff";
      corner_radius = 16;
      shadow = true;
      title_bar_height = 26;
      font = "JetBrainsMono Nerd Font";
      font_size = 10;
      title_align = "center";
      default_mode = "minimal";
      border_width = 2;
      border_color = "#6a5a99";
      border_color_focused = "#e2d4ff";
      opacity = 1.0;
      opacity_focused = 1.0;
      blur = true;
    };

    effects = {
      blur_radius = 3;
      blur_strength = 1.2;
      animation_speed = 0.4;
      animation_scale = 0.98;
      animate_blur_fps = 0;
    };

    # The wallpaper is drawn by the Quickshell desktop layer (caelestia-desktop),
    # so driftwm itself needs no built-in background.
    background = {
      type = "none";
    };

    output.outline = {
      color = "#d9c8ff";
      thickness = 1;
      opacity = 0.35;
    };

    keybindings = {
      # --- запуск ---
      "mod+t" = "exec-terminal";
      "mod+d" = "exec-launcher";
      "mod+alt+l" = "spawn swaylock -f -c 2a2145";
      "mod+shift+e" = "spawn caelestia-powermenu";
      "mod+shift+t" = "toggle-decoration server";

      # --- раскладка (tap-binding, xkb grp не нужен) ---
      "alt+shift" = "switch-layout next";
      "mod+space" = "switch-layout next";

      # --- окна ---
      "mod+q" = "close-window";
      "mod+shift+q" = "suspend-window";

      # --- примерные размеры окна (Win+Shift+1..4), экран 1920x1080 ---
      "mod+shift+1" = "spawn driftwm msg resize 800 560";
      "mod+shift+2" = "spawn driftwm msg resize 1100 740";
      "mod+shift+3" = "spawn driftwm msg resize 1400 920";
      "mod+shift+4" = "spawn driftwm msg resize 1750 1010";
      "mod+f" = "fit-window-snapped";
      "mod+m" = "fit-window";
      "mod+shift+f" = "toggle-fullscreen";
      "mod+c" = "center-window";
      "mod+x" = "focus-center";
      "mod+a" = "home-toggle";
      "mod+r" = "fill-window";

      # --- навигация hjkl, как в niri ---
      "mod+h" = "focus-nearest left";
      "mod+j" = "focus-nearest down";
      "mod+k" = "focus-nearest up";
      "mod+l" = "focus-nearest right";

      "mod+shift+h" = "move-to-snap left";
      "mod+shift+j" = "move-to-snap down";
      "mod+shift+k" = "move-to-snap up";
      "mod+shift+l" = "move-to-snap right";

      "mod+ctrl+h" = "pan-viewport left";
      "mod+ctrl+j" = "pan-viewport down";
      "mod+ctrl+k" = "pan-viewport up";
      "mod+ctrl+l" = "pan-viewport right";

      # --- скриншоты ---
      "mod+shift+s" = "spawn caelestia-shot region";
      "mod+ctrl+s" = "spawn caelestia-shot screen";
      "mod+alt+s" = "spawn caelestia-shot window";
      "mod+s" = "spawn ${caelestia-shot}/bin/caelestia-shot region";
      "Print" = "spawn caelestia-shot screen";
      "shift+Print" = "spawn caelestia-shot region";
      "ctrl+Print" = "spawn caelestia-shot window";

      # --- медиа / железо ---
      "XF86AudioMicMute" = "spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
    };

    window_rules = [
      # PSVR: Monado renders stereo into a fullscreen window with app_id "openxr".
      {
        app_id = "openxr";
        output = "DP-1";
        fullscreen = true;
        focus_on_open = false;
        restore_windows = false;
      }
      # Layer-shell stacking for the Caelestia overlay.
      # (layers: desktop/widgets go to the background layer, snow/lights above windows,
      # corner dock/tray above the snow)
      {
        app_id = "caelestia-desktop";
        widget = true;
      }
      {
        app_id = "caelestia-festive";
        layer_order = 10;
      }
      {
        app_id = "caelestia-dock";
        layer_order = 20;
      }
      {
        app_id = "caelestia-tray-menu";
        layer_order = 30;
      }
    ];
  };
in
{
  xdg.configFile = {
    # Quickshell config (pure QML, runs interpreted by quickshell)
    "quickshell/caelestia-drift".source = ./caelestia-drift;

    # Wallpaper and fuzzel theme for the Caelestia session
    "rice-caelestia/wallpaper.png".source = ./assets/rice-caelestia/wallpaper.png;
    "rice-caelestia/fuzzel.ini".source = ./assets/rice-caelestia/fuzzel.ini;

    # Separate driftwm config, loaded by the Driftwm Caelestia session via DRIFTWM_CONFIG
    "rice-caelestia/driftwm.toml".source = toml.generate "driftwm-caelestia.toml" driftwmSettings;
  };

  home.packages = [
    caelestia-launcher
    caelestia-shot
    caelestia-powermenu
  ];
}
