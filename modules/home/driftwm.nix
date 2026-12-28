{ config, lib, pkgs, inputs, ... }:

let
  wm = config.wayland.windowManager.driftwm;
  wallpapers = "${wm.package}/share/driftwm/wallpapers";
  seed = import ./lib/seed-file.nix { inherit pkgs; };

  # Monolith 7.x из флейка (в nixpkgs лежит старый 2.x), с патчем для DriftWM:
  # фон рисует сам DriftWM в координатах канваса, а не статичный layer-shell слой
  # Monolith (его слой скрыт правилом opacity = 0 ниже).
  monolith = import ../lib/monolith-compat.nix {
    inherit pkgs;
    monolith = inputs.monolith.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };

  screenshot = pkgs.writeShellScriptBin "drifshot" ''
    set -eu
    dir="$HOME/Pictures/Screenshots"
    mkdir -p "$dir"
    file="$dir/$(date '+Screenshot from %Y-%m-%d %H-%M-%S.png')"
    case "''${1:-region}" in
      region) grim -g "$(slurp -d)" "$file" ;;
      screen) grim "$file" ;;
      window) driftwm msg screenshot window -o - > "$file" ;;
      *) echo "usage: drifshot [region|screen|window]" >&2; exit 1 ;;
    esac
    wl-copy < "$file"
    notify-send -a drifshot "Скриншот сохранён" "$file"
  '';

  # flameshot со сборкой USE_WAYLAND_GRIM: захват напрямую через grim,
  # без портала — xdg-desktop-portal-wlr под driftwm периодически
  # отвечает success с пустым файлом, и flameshot падает.
  # flameshot 15.0.0 + патч: wlr-портал иногда шлёт Response раньше,
  # чем допишет файл скриншота — flameshot читает пустоту и абортится
  # («Не удалось захватить экран» / «Screenshot aborted»).
  # Патч заставляет его подождать запись файла (до 3 сек).
  flameshotGrim = pkgs.flameshot.overrideAttrs (old: {
    patches = (old.patches or []) ++ [ ./assets/patches/flameshot-portal-race.patch ];
  });

  # flameshot: каждый раз свежий процесс — живой демон под driftwm
  # ломает оверлей (фон не рисуется), поэтому перед gui прибиваем его.
  # Запуск через systemd scope app-org.flameshot.Flameshot-<rand>.scope:
  # xdg-desktop-portal выдаёт non-interactive скриншот только процессам
  # с распознанной личностью (unit app-<appid>-<rand>.scope + существующий
  # <appid>.desktop) или с правом в permission store. Без scope flameshot
  # получает app_id='' и мгновенный Response=2 (отказ). Важно: ровно ОДИН
  # завершающий -<alnum> сегмент — regex портала отрезает только один.
  # Права в store: org.flameshot.Flameshot → yes (granted 2026-12-11).
  # env -i: без него в процесс попадает мусорный LD_LIBRARY_PATH и т.п.
  flameshotGui = pkgs.writeShellScriptBin "flameshot-gui" ''
    pkill -x flameshot 2>/dev/null || true
    sleep 0.3
    exec systemd-run --user --quiet --scope \
      -u "app-org.flameshot.Flameshot-$RANDOM.scope" \
      env -i \
      HOME=/home/dobo USER=dobo LOGNAME=dobo \
      PATH=/run/current-system/sw/bin:${flameshotGrim}/bin \
      XDG_RUNTIME_DIR=/run/user/$UID \
      DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$UID/bus \
      WAYLAND_DISPLAY=wayland-1 \
      XDG_CURRENT_DESKTOP=driftwm \
      XDG_SESSION_TYPE=wayland \
      ${flameshotGrim}/bin/flameshot gui
  '';

  powermenu = pkgs.writeShellScriptBin "powermenu" ''
    choice="$(printf '⏻  Выключить\n󰜉  Перезагрузить\n󰒲  Сон\n󰗽  Выйти\n󰌾  Блокировка' \
      | fuzzel --dmenu --prompt '  ' --width 20 --lines 5)"
    case "$choice" in
      *Выключить) systemctl poweroff ;;
      *Перезагрузить) systemctl reboot ;;
      *Сон) systemctl suspend ;;
      *Выйти) driftwm msg action quit ;;
      *Блокировка) swaylock -f -c 000000 ;;
    esac
  '';

  # Декларативная база клавиатурной карты для Monolith на DriftWM (niri-подобный KDL).
  # При активации копируется в ~/.config/driftwm/monolith/keymap.kdl как живой файл:
  # Settings → Keyboard shortcuts меняет его, а drift_conf.py собирает из него
  # ~/.config/driftwm/config.toml. Если этот файл в Nix не менялся, правки из
  # настроек переживают последующие hm/rebuild.
  driftwmKeymap = pkgs.writeText "driftwm-monolith-keymap.kdl" ''
    // Declarative DriftWM keymap (translated by Monolith's drift_keys.py)
    binds {
        // ── запуск и текущие бинды DriftWM ──────────────────────────────
        Mod+T hotkey-overlay-title="Open a Terminal" { spawn "foot"; }
        Mod+D hotkey-overlay-title="Launcher" { spawn "monolith" "msg" "toggle" "launcher"; }
        Mod+Alt+L { spawn "swaylock" "-f" "-c" "000000"; }
        Mod+Shift+E { spawn "${powermenu}/bin/powermenu"; }
        Mod+Shift+T { spawn "${wm.package}/bin/driftwm" "msg" "action" "toggle-decoration" "server"; }

        // ── раскладка ───────────────────────────────────────────────────
        Alt+Shift { switch-layout next; }
        Mod+Space { switch-layout next; }

        // ── окна ────────────────────────────────────────────────────────
        Mod+Q { close-window; }
        Mod+Shift+Q { spawn "${wm.package}/bin/driftwm" "msg" "action" "suspend-window"; }
        Mod+Shift+1 { spawn "${wm.package}/bin/driftwm" "msg" "resize" "800" "560"; }
        Mod+Shift+2 { spawn "${wm.package}/bin/driftwm" "msg" "resize" "1100" "740"; }
        Mod+Shift+3 { spawn "${wm.package}/bin/driftwm" "msg" "resize" "1400" "920"; }
        Mod+Shift+4 { spawn "${wm.package}/bin/driftwm" "msg" "resize" "1750" "1010"; }
        # R — fill-window: развернуть в свободное место с обычными отступами,
        #     не заезжая под панель/трей; F — fit-window-snapped: без отступов;
        #     Shift+F — toggle-fullscreen: суперокно на весь экран поверх всего.
        Mod+R { expand-column-to-available-width; }
        Mod+F { spawn "${wm.package}/bin/driftwm" "msg" "action" "fit-window-snapped"; }
        Mod+Shift+F { fullscreen-window; }
        Mod+M { maximize-column; }
        Mod+Shift+M { maximize-column; }
        Mod+C { center-column; }
        Mod+X { spawn "${wm.package}/bin/driftwm" "msg" "action" "focus-center"; }
        Mod+A { spawn "${wm.package}/bin/driftwm" "msg" "action" "home-toggle"; }

        // ── навигация hjkl ──────────────────────────────────────────────
        Mod+H { focus-window-left; }
        Mod+J { focus-window-down; }
        Mod+K { focus-window-up; }
        Mod+L { focus-window-right; }
        Mod+Shift+H { move-window-left; }
        Mod+Shift+J { move-window-down; }
        Mod+Shift+K { move-window-up; }
        Mod+Shift+L { move-window-right; }
        Mod+Ctrl+H { spawn "${wm.package}/bin/driftwm" "msg" "action" "pan-viewport" "left"; }
        Mod+Ctrl+J { spawn "${wm.package}/bin/driftwm" "msg" "action" "pan-viewport" "down"; }
        Mod+Ctrl+K { spawn "${wm.package}/bin/driftwm" "msg" "action" "pan-viewport" "up"; }
        Mod+Ctrl+L { spawn "${wm.package}/bin/driftwm" "msg" "action" "pan-viewport" "right"; }
        Mod+Left { focus-window-left; }
        Mod+Right { focus-window-right; }
        Mod+Up { focus-window-up; }
        Mod+Down { focus-window-down; }
        Mod+Shift+Left { move-window-left; }
        Mod+Shift+Right { move-window-right; }
        Mod+Shift+Up { move-window-up; }
        Mod+Shift+Down { move-window-down; }
        Mod+Ctrl+Left { spawn "${wm.package}/bin/driftwm" "msg" "action" "pan-viewport" "left"; }
        Mod+Ctrl+Right { spawn "${wm.package}/bin/driftwm" "msg" "action" "pan-viewport" "right"; }
        Mod+Ctrl+Up { spawn "${wm.package}/bin/driftwm" "msg" "action" "pan-viewport" "up"; }
        Mod+Ctrl+Down { spawn "${wm.package}/bin/driftwm" "msg" "action" "pan-viewport" "down"; }

        // ── Monolith: меню и приложения на свободных клавишах ───────────
        Mod+B hotkey-overlay-title="Web browser" { spawn "monolith" "browser"; }
        Mod+E hotkey-overlay-title="Files" { spawn "monolith" "files"; }
        Mod+Escape hotkey-overlay-title="Task manager" { spawn "monolith" "tasks"; }
        Mod+Shift+Slash { show-hotkey-overlay; }
        Mod+O repeat=false { toggle-overview; }
        Mod+N { spawn "monolith" "msg" "toggle" "network"; }
        Mod+V hotkey-overlay-title="Side panel" { spawn "monolith" "msg" "toggle" "sidebar"; }
        Mod+Alt+C { spawn "monolith" "msg" "toggle" "clipboard"; }
        Mod+P { spawn "monolith" "msg" "toggle" "cheatsheet"; }
        Mod+G hotkey-overlay-title="Wellbeing" { spawn "monolith" "hub" "wellbeing"; }
        Mod+Alt+M { spawn "monolith" "msg" "toggle" "music"; }
        Mod+Alt+W { spawn "monolith" "msg" "toggle" "wallpaper"; }
        Mod+Alt+H { spawn "monolith" "msg" "toggle" "settings"; }
        Mod+Period hotkey-overlay-title="Emoji" { spawn "monolith" "msg" "toggle" "emoji"; }
        Mod+Z { spawn "monolith" "msg" "toggle" "launcher"; }
        Mod+I { spawn "monolith" "appimages"; }
        Mod+Tab { spawn "monolith" "msg" "toggle" "switcher"; }
        Mod+Alt+V { spawn "monolith" "msg" "toggle" "clipboard"; }

        // ── DriftWM defaults, которые Settings умеет редактировать ──────
        Mod+Return { spawn "foot"; }
        Mod+1 { focus-workspace 1; }
        Mod+2 { focus-workspace 2; }
        Mod+3 { focus-workspace 3; }
        Mod+4 { focus-workspace 4; }
        Mod+W { toggle-overview; }
        Mod+Shift+W { spawn "${wm.package}/bin/driftwm" "msg" "action" "zoom-to-fit-snapped"; }
        Mod+Equal { spawn "${wm.package}/bin/driftwm" "msg" "action" "zoom-in"; }
        Mod+Minus { spawn "${wm.package}/bin/driftwm" "msg" "action" "zoom-out"; }
        Mod+0 { spawn "${wm.package}/bin/driftwm" "msg" "action" "zoom-reset"; }
        Mod+Ctrl+Shift+Q { spawn "${wm.package}/bin/driftwm" "msg" "action" "quit"; }
        Alt+Tab { spawn "${wm.package}/bin/driftwm" "msg" "action" "cycle-windows" "forward"; }
        Alt+Shift+Tab { spawn "${wm.package}/bin/driftwm" "msg" "action" "cycle-windows" "backward"; }
        Mod+Alt+Left { spawn "${wm.package}/bin/driftwm" "msg" "action" "send-to-output" "left"; }
        Mod+Alt+Right { spawn "${wm.package}/bin/driftwm" "msg" "action" "send-to-output" "right"; }
        Mod+Alt+Up { spawn "${wm.package}/bin/driftwm" "msg" "action" "send-to-output" "up"; }
        Mod+Alt+Down { spawn "${wm.package}/bin/driftwm" "msg" "action" "send-to-output" "down"; }

        // ── медиа, громкость, яркость ───────────────────────────────────
        XF86AudioMicMute { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle"; }
        XF86AudioRaiseVolume { spawn "wpctl" "set-volume" "-l" "1" "@DEFAULT_AUDIO_SINK@" "5%+"; }
        XF86AudioLowerVolume { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%-"; }
        XF86AudioMute { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle"; }
        XF86AudioPlay { spawn "playerctl" "play-pause"; }
        XF86AudioPause { spawn "playerctl" "play-pause"; }
        XF86AudioStop { spawn "playerctl" "stop"; }
        XF86AudioPrev { spawn "playerctl" "previous"; }
        XF86AudioNext { spawn "playerctl" "next"; }
        XF86MonBrightnessUp { spawn "brightnessctl" "set" "+5%"; }
        XF86MonBrightnessDown { spawn "brightnessctl" "set" "5%-"; }

        // ── скриншоты ───────────────────────────────────────────────────
        Mod+Shift+S { spawn "${screenshot}/bin/drifshot" "region"; }
        Mod+Ctrl+S { spawn "${screenshot}/bin/drifshot" "screen"; }
        Mod+Alt+S { spawn "${screenshot}/bin/drifshot" "window"; }
        Mod+S { spawn "${flameshotGui}/bin/flameshot-gui"; }
        Print { spawn "${screenshot}/bin/drifshot" "screen"; }
        Shift+Print { spawn "${screenshot}/bin/drifshot" "region"; }
        Ctrl+Print { spawn "${screenshot}/bin/drifshot" "window"; }
    }
  '';

  driftwmBase = {
    mod_key = "super";
    focus_follows_mouse = false;
    focus_placement = "center";
    window_placement = "auto";

    # Шелл: Monolith (Rust, layer-shell). Рисует только по damage —
    # 0% CPU у бара и ~1% GPU в простое.
    autostart = [
      "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"
      #
      # `start --login` сам определяет DriftWM (setsid native-run), выполняет
      # first_login (startup apps, system_settings) и пересобирает config.toml.
      "${monolith}/bin/monolith start --login"
    ];

    session = {
      suspend_on_close = false;
      restore_windows = true;
      restore_camera = true;
      restore_bookmarks = true;
    };

    # PSVR: Monado рендерит стерео-картинку в полноэкранное окно с app_id
    # "openxr". Кладём его на выход, где висит блок PSVR (здесь DP-1).
    window_rules = [
      {
        app_id = "openxr";
        output = "DP-1";
        fullscreen = true;
        focus_on_open = false;
        restore_windows = false;
      }
      # Monolith рисует обои отдельным layer-shell слоем, закреплённым за
      # экраном (поэтому они не двигались бы с камерой). Прячем его, а фон
      # канваса рисует сам DriftWM своим бесшовным shader-фоном из my-config
      # (dark_sea.glsl: скроллится и зумится вместе с камерой).
      {
        app_id = "monolith-native-wallpaper";
        opacity = 0.0;
      }
    ];

    env = {
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
      MOZ_ENABLE_WAYLAND = "1";
      # Qt-приложения нативно под Wayland, с откатом на xcb/XWayland
      QT_QPA_PLATFORM = "wayland;xcb";
      # Терминал и лаунчер по умолчанию — как в старом конфиге (exec-terminal/exec-launcher)
      TERMINAL = "foot";
      LAUNCHER = "fuzzel";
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

    decorations = {
      bg_color = "#1a1b26";
      fg_color = "#c0caf5";
      corner_radius = 14;
      shadow = true;
      title_bar_height = 26;
      font = "JetBrainsMono Nerd Font";
      font_size = 10;
      title_align = "center";
      default_mode = "minimal";
      border_width = 2;
      border_color = "#2a2e42";
      border_color_focused = "#7aa2f7";
      opacity = 0.96;
      opacity_focused = 1.0;
      blur = true;
    };

    # Blur подешевле: на встроенной AMD (Renoir)
    # радиус 5 + strength 1.6 заметно грели GPU при каждом композите.
    effects = {
      blur_radius = 3;
      blur_strength = 1.2;
      animation_speed = 0.4;
      animation_scale = 0.98;
      # 0 = не пересэмплировать фон под размытыми окнами каждый кадр;
      # при панораме/зуме размытие всё равно обновляется.
      animate_blur_fps = 0;
    };

    # ВАЖНО: статичный шейдер + cache_shader. Анимированный GLSL
    # (fast_smoke) заставлял перерисовывать весь экран на каждый кадр,
    # который генерит bar (Noctalia): GPU уходил в ~75% на простое.
    # dark_sea — тот же дым, но замороженный, кэшируется и панорамится.
    background = {
      type = "shader";
      path = "${wallpapers}/static/dark_sea.glsl";
      cache_shader = true;
    };

    output.outline = {
      color = "#7aa2f7";
      thickness = 1;
      opacity = 0.35;
    };
  };

in
{
  wayland.windowManager.driftwm.enable = true;

  # my-config.toml — декларативная база (симлинк в стор). Monolith читает её и
  # генерирует живой ~/.config/driftwm/config.toml из неё + runtime-настроек
  # (settings.json) + редактируемой карты клавиш (keymap.kdl). При изменении
  # этого файла в Nix база обновляется, а правки из Settings сохраняются в
  # runtime-файлах.
  xdg.configFile."driftwm/monolith/my-config.toml".source =
    (pkgs.formats.toml { }).generate "driftwm-monolith-base.toml" driftwmBase;

  home.activation.monolithDriftwm = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH="${lib.makeBinPath ([ pkgs.coreutils pkgs.diffutils pkgs.python3 monolith ] ++ lib.optional (wm.package != null) wm.package)}:$PATH"
    run ${seed}/bin/monolith-nix-seed ${driftwmKeymap} "$HOME/.config/driftwm/monolith/keymap.kdl"
    drift_out="$(${pkgs.python3}/bin/python3 ${monolith}/share/monolith/shell/scripts/drift_conf.py build 2>&1 || true)"
    case "$drift_out" in
      *'"ok": true'*) ;;
      *) echo "Monolith DriftWM: $drift_out" >&2 ;;
    esac
  '';

  home.packages = [
    screenshot
    flameshotGui
    powermenu
    pkgs.polkit_gnome
    pkgs.slurp
    pkgs.grim
    pkgs.wl-clipboard
    pkgs.libnotify
    pkgs.pavucontrol
  ];

}
