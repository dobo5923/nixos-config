{ ... }:

let
  # Статические конфиги ретро-райса: openbox, urxvt, conky, dunst,
  # stalonetray, sxhkd и dmenu-скрипты. Всё лежит в ~/.config/rice-amber,
  # пути rice-gray не затрагиваются — райсы живут параллельно как
  # отдельные сессии в ly.
  assets = ./assets/rice-amber;
in
{
  xdg.configFile = {
    # Весь райс одним каталогом: скрипты ссылаются на
    # ~/.config/rice-amber/..., поэтому структура должна сохраняться.
    "rice-amber".source = assets;

    # Пути, которые openbox ищет сам.
    "openbox/rc.xml".source = assets + "/openbox/rc.xml";
    "openbox/menu.xml".source = assets + "/openbox/menu.xml";

    # Автостарт openbox-сессии (выполняется openbox при старте).
    "openbox/autostart".text = ''
      #!/bin/sh
      # rice-amber — автостарт openbox. Всё райсовое — в ~/.config/rice-amber.

      RICE="$HOME/.config/rice-amber"

      unset WAYLAND_DISPLAY
      export XDG_CURRENT_DESKTOP=openbox
      export XDG_SESSION_DESKTOP=openbox
      export XDG_SESSION_TYPE=x11
      # Qt-приложения — строго xcb: wayland-дисплея в этой сессии нет.
      export QT_QPA_PLATFORM=xcb
      export GTK_THEME=adw-gtk3-dark

      # Ресурсы urxvt и тёплый чёрный корень вместо обоев.
      xrdb -merge "$RICE/Xresources"
      xsetroot -solid "#0d0a05"

      # Ретро-энергосбережение: скринсейвер через 7 минут, гашение — 15.
      xset s 420 420
      xset dpms 0 0 900

      # Управление (sxhkd с rice-amber конфигом), уведомления, карточка, трей.
      sxhkd -c "$RICE/sxhkd/sxhkdrc" &
      dunst --config "$RICE/dunstrc" &
      conky -c "$RICE/conky.conf" &
      stalonetray &

      # Полноценный трей: сеть, bluetooth, звук, флешки.
      nm-applet &
      blueman-applet &
      pasystray &
      udiskie --tray &
    '';

  };

  # stalonetray читает только ~/.stalonetrayrc (не XDG) — путь свободен.
  home.file.".stalonetrayrc".source = assets + "/stalonetrayrc";

  # Кастомная тема openbox: темы ищутся в ~/.themes и XDG_DATA_DIRS,
  # но не в ~/.config, поэтому живёт в ~/.local/share/themes.
  xdg.dataFile."themes/AmberCRT/openbox-3/themerc".source =
    assets + "/openbox/theme/openbox-3/themerc";
  xdg.dataFile."themes/AmberCRT/openbox-3/xbm".source =
    assets + "/openbox/theme/openbox-3/xbm";
}
