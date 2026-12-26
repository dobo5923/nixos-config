{ pkgs, ... }:

let
  checkPsvr = ''
    if ! lsusb -d 054c:09af >/dev/null 2>&1; then
      echo "PSVR (054c:09af) не найден в USB. Проверьте: PC HDMI -> PU HDMI IN, PC USB -> PU USB, шлем -> PU." >&2
      ${pkgs.libnotify}/bin/notify-send -a psvr "PSVR не найден" "Подключите блок PU (USB + HDMI) и включите шлем." >/dev/null 2>&1 || true
      exit 1
    fi
  '';

  waylandEnv = ''
    export XRT_COMPOSITOR_FORCE_WAYLAND=1
    export XRT_COMPOSITOR_XCB_FULLSCREEN=1
    export XRT_COMPOSITOR_SCALE_PERCENTAGE=100
  '';

  # Патчер EDID: чистит YCbCr-флаги, из-за которых amdgpu может не выводить
  # картинку на PSVR. Запускается от пользователя (sysfs читается без root).
  edidFixPy = pkgs.writeText "psvr-edid-fix.py" ''
    import glob
    import os
    import subprocess
    import sys

    REPO = "/etc/nixos"
    if not os.path.isdir(REPO):
        REPO = os.path.expanduser("~/nixos-config")
    OUT = os.path.join(REPO, "modules", "system", "psvr", "psvr-edid.bin")
    requested = sys.argv[1].strip() if len(sys.argv) > 1 else ""

    def pnp_id(data):
        m = (data[8] << 8) | data[9]
        return "".join(chr(((m >> shift) & 0x1F) + 64) for shift in (10, 5, 0))

    def monitor_name(data):
        for off in (54, 72, 90, 108):
            d = data[off:off + 18]
            if len(d) == 18 and d[3] == 0xFC:
                return d[5:18].split(b"\n")[0].decode("ascii", "ignore").strip()
        return ""

    def is_psvr(data):
        title = monitor_name(data).upper()
        return "SIE" in title or "HMD" in title

    def read_text(path):
        try:
            with open(path, encoding="utf-8") as f:
                return f.read().strip()
        except OSError:
            return ""

    candidates = []
    for edid_path in sorted(glob.glob("/sys/class/drm/card*-*/edid")):
        folder = os.path.dirname(edid_path)
        base = os.path.basename(folder)
        if "-" not in base:
            continue
        name = base.split("-", 1)[1]
        if name.startswith(("eDP", "LVDS", "DSI")):
            continue
        if read_text(os.path.join(folder, "status")) != "connected":
            continue
        try:
            with open(edid_path, "rb") as f:
                data = f.read()
        except OSError:
            continue
        if len(data) < 128:
            continue
        candidates.append((name, data))

    if requested:
        chosen = [c for c in candidates if c[0] == requested]
        if not chosen:
            sys.exit("Коннектор %s не найден/не подключён. Доступно: %s" % (requested, [c[0] for c in candidates]))
    else:
        psvr = [c for c in candidates if is_psvr(c[1])]
        if len(psvr) == 1:
            chosen = psvr
        elif len(candidates) == 1:
            chosen = candidates
        elif candidates:
            sys.exit("Найдено несколько внешних выходов: %s. Укажите нужный: psvr-edid-fix DP-1" % ", ".join(c[0] for c in candidates))
        else:
            sys.exit("Подключённые внешние выходы не найдены. Подключите и включите PSVR (блок PU) и повторите.")

    name, data = chosen[0]
    if data[0:8] != b"\x00\xff\xff\xff\xff\xff\xff\x00":
        sys.exit("%s: файл не похож на EDID" % name)
    print("Коннектор: %s, производитель: %s, устройство: %s, размер EDID: %d байт" % (name, pnp_id(data), monitor_name(data), len(data)))

    out = bytearray(data)
    notes = []
    for off in range(0, len(out) - 127, 128):
        blk = bytearray(out[off:off + 128])
        if blk[0] != 0x02:
            continue
        changed = False
        if blk[3] & 0x30:
            blk[3] &= 0xCF
            notes.append("CEA: сброшены флаги YCbCr 4:4:4 / 4:2:2")
            changed = True
        dtd = blk[2] if 0 < blk[2] <= 127 else 127
        i = 4
        while i < dtd:
            hdr = blk[i]
            tag = (hdr >> 5) & 0x07
            length = hdr & 0x1F
            if i + 1 + length > dtd:
                break
            if tag == 3 and length >= 6 and blk[i + 1:i + 4] == b"\x03\x0c\x00":
                idx = i + 1 + 5
                if blk[idx] & 0x78:
                    blk[idx] &= 0x87
                    notes.append("HDMI VSDB: сброшены флаги Deep Color / YCbCr 4:4:4")
                    changed = True
            i += 1 + length
        if changed:
            blk[127] = (256 - (sum(blk[:127]) & 0xFF)) & 0xFF
            out[off:off + 128] = blk

    if not notes:
        print("В EDID не найдено флагов YCbCr/Deep Color — оверрайд, скорее всего, не нужен.")
        sys.exit(0)

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "wb") as f:
        f.write(out)
    print("Изменения:")
    for note in notes:
        print("  -", note)
    print("Сохранено: %s" % OUT)

    try:
        rel = os.path.relpath(OUT, REPO)
        subprocess.run(["git", "-C", REPO, "add", rel], check=True)
        print("Файл добавлен в git.")
    except Exception as exc:
        print("Не удалось выполнить git add: %s" % exc)
        print("Добавьте вручную: git -C %s add modules/system/psvr/psvr-edid.bin" % REPO)

    print()
    print("Дальше: sudo nixos-rebuild switch --flake /etc/nixos#nixos && reboot")
  '';
in
{
  # WayVR: шлем не управляет мышью/курсором ноутбука — указатель от головы
  # выключен, эмуляция ввода (uinput) выключена.
  xdg.configFile."wayvr/conf.d/10-psvr.yaml".text = ''
    # PSVR (Monado): без контроллеров, управление только с ноутбука.
    handsfree_pointer: None
    input_emulation_method: None
  '';

  # Раскладка WayVR для просмотра видео: только большой экран ноутбука перед
  # глазами, без клавиатуры, watch и синего skybox. Файл назван zzz-*, чтобы
  # читаться после zz-saved-*.json5 (которые WayVR сохраняет сам) и всегда
  # перекрывать сохранённое состояние.
  xdg.configFile."wayvr/conf.d/zzz-psvr.yaml".text = ''
    enable_watch: false
    use_skybox: false
    use_passthrough: false
    grid_opacity: 0.0
    handsfree_pointer: None
    input_emulation_method: None
    default_positioning: Floating
    default_overlay_scale: 0.65
    sets:
      - name: eDP-1
        overlays:
          eDP-1:
            alpha: 1.0
            grabbable: true
            interactable: false
            positioning: Floating
            curvature: null
            saved_transform: null
  '';

  home.packages = [
    (pkgs.writeShellScriptBin "psvr-status" ''
      #!/usr/bin/env bash
      set -u

      echo "== USB =="
      if lsusb -d 054c:09af 2>/dev/null; then :; else echo "PSVR (054c:09af) не найден"; fi

      echo
      echo "== DRM =="
      found=0
      for d in /sys/class/drm/card*-*; do
        [ -d "$d" ] || continue
        base="$(basename "$d")"
        conn="''${base#*-}"
        st="$(cat "$d/status" 2>/dev/null || echo unknown)"
        if [ "$st" = "connected" ]; then
          echo "$conn: connected"
          if [ -r "$d/modes" ]; then
            head -n 3 "$d/modes" | sed 's/^/    /'
          fi
          found=1
        fi
      done
      [ "$found" = 1 ] || echo "подключённых выходов нет"

      echo
      echo "== driftwm outputs =="
      driftwm msg state --json 2>/dev/null \
        | ${pkgs.jq}/bin/jq -r '.Ok.State.outputs[] | "  \(.name) \(.size[0])x\(.size[1]) active=\(.active)"' 2>/dev/null \
        || echo "  (driftwm недоступен)"

      echo
      echo "== OpenXR runtime =="
      ls -l /etc/xdg/openxr/1/active_runtime.json 2>&1

      echo
      echo "== monado =="
      systemctl --user is-active monado.socket monado.service 2>&1 | paste -sd' ' - || true
      pgrep -u "$USER" -a wayvr || echo "WayVR не запущен"

      echo
      echo "== EDID override =="
      if [ -f /etc/nixos/modules/system/psvr/psvr-edid.bin ]; then
        echo "подготовлен: /etc/nixos/modules/system/psvr/psvr-edid.bin"
      else
        echo "нет (запустите psvr-edid-fix при подключённом PSVR, если на AMD нет изображения)"
      fi
    '')

    (pkgs.writeShellScriptBin "psvr-edid-fix" ''
      #!/usr/bin/env bash
      set -euo pipefail
      exec ${pkgs.python3}/bin/python3 ${edidFixPy} "''${1:-}"
    '')

    (pkgs.writeShellScriptBin "psvr-test" ''
      #!/usr/bin/env bash
      set -u
      ${checkPsvr}
      ${waylandEnv}
      if pgrep -u "$USER" -x wayvr >/dev/null 2>&1; then
        echo "WayVR уже запущен — сначала выполните psvr-stop." >&2
        exit 1
      fi
      systemctl --user start monado.socket >/dev/null 2>&1 || true
      exec ${pkgs.xrgears}/bin/xrgears
    '')

    (pkgs.writeShellScriptBin "psvr-browser" ''
      #!/usr/bin/env bash
      set -u
      ${checkPsvr}
      ${waylandEnv}
      systemctl --user start monado.socket >/dev/null 2>&1 || true

      # Браузер запускается обычным окном на рабочем столе (eDP-1), звук идёт
      # на штатный вывод ноутбука; WayVR лишь показывает захваченный экран в VR.
      browser="''${PSVR_BROWSER:-firefox}"
      if command -v "$browser" >/dev/null 2>&1; then
        if [ "$#" -gt 0 ]; then
          setsid -f "$browser" "$@" >/dev/null 2>&1 || true
        elif ! pgrep -u "$USER" -f "$(basename "$browser")" >/dev/null 2>&1; then
          setsid -f "$browser" >/dev/null 2>&1 || true
        fi
      else
        echo "Браузер $browser не найден (задайте PSVR_BROWSER=vivaldi или firefox)." >&2
      fi
      sleep 1

      if [ "''${PSVR_NO_WAYVR:-0}" = "1" ]; then
        exit 0
      fi

      # tuxVRdome (360-видео) тоже OpenXR-приложение — на время выключаем.
      pkill -u "$USER" -x tuxvrdome 2>/dev/null || true

      setsid -f wayvr --openxr --replace --show -l /tmp/wayvr.log >/dev/null 2>&1
      sleep 2
      if pgrep -u "$USER" -x wayvr >/dev/null 2>&1; then
        # WayVR создаёт по набору на каждый экран и по умолчанию оставляет
        # активным последний (DP-1 — выход самого шлема, его зеркалить не надо).
        # Переключаемся на набор 1 — экран ноутбука eDP-1.
        for _ in 1 2 3 4 5; do
          wayvrctl switch-set 1 >/dev/null 2>&1 && break
          sleep 0.5
        done
        echo "WayVR запущен (набор 1 — экран ноутбука). Лог: /tmp/wayvr.log"
        echo "Показать/скрыть/перецентрировать: wayvrctl show-hide"
        echo "Клик лазером (наведение головой): psvr-click [right|middle]"
      else
        echo "WayVR не запустился — смотрите /tmp/wayvr.log" >&2
        tail -n 20 /tmp/wayvr.log >&2 2>/dev/null || true
        exit 1
      fi
    '')

    (pkgs.writeShellScriptBin "psvr-click" ''
      #!/usr/bin/env bash
      set -u
      mod=""
      case "''${1:-left}" in
        right) mod="right-modifier" ;;
        middle) mod="middle-modifier" ;;
      esac
      if [ -n "$mod" ]; then
        wayvrctl handsfree press "$mod" >/dev/null 2>&1 || true
      fi
      wayvrctl handsfree press click >/dev/null 2>&1
      sleep 0.08
      wayvrctl handsfree release click >/dev/null 2>&1
      if [ -n "$mod" ]; then
        wayvrctl handsfree release "$mod" >/dev/null 2>&1 || true
      fi
    '')

    (pkgs.writeShellScriptBin "psvr-360" ''
      #!/usr/bin/env bash
      set -u
      if [ "$#" -lt 1 ]; then
        echo "Использование: psvr-360 <видеофайл | URL YouTube>" >&2
        echo "Например: psvr-360 ~/Videos/roll_360.mp4" >&2
        echo "          psvr-360 'https://www.youtube.com/watch?v=...'" >&2
        exit 1
      fi
      ${checkPsvr}
      ${waylandEnv}
      # tuxVRdome — отдельное OpenXR-приложение, WayVR на время выключаем.
      pkill -u "$USER" -x wayvr 2>/dev/null || true
      pkill -u "$USER" -x tuxvrdome 2>/dev/null || true
      sleep 1
      systemctl --user start monado.socket >/dev/null 2>&1 || true
      echo "Клавиши (окно tuxVRdome на ноутбуке должно быть в фокусе):"
      echo "  Tab меню | Space пауза | ←/→ перемотка | A/D поворот | P проекция | L стерео"
      echo "  Q/E размер | W/S дистанция | R центрировать | C кривизна | Esc Esc выход"
      exec tuxvrdome --hwdec=auto-safe "$@"
    '')

    (pkgs.writeShellScriptBin "psvr-stop" ''
      #!/usr/bin/env bash
      set -u
      pkill -u "$USER" -x wayvr 2>/dev/null || true
      pkill -u "$USER" -x tuxvrdome 2>/dev/null || true
      pkill -u "$USER" -x xrgears 2>/dev/null || true
      systemctl --user stop monado.service 2>/dev/null || true
      echo "WayVR/плеер/тест остановлены, monado.service остановлен."
    '')
  ];
}
