{ lib, pkgs, ... }:

{
  services.displayManager.defaultSession = lib.mkForce "niri";

  # GNOME выключен
  services.displayManager.gdm.enable = false;
  services.desktopManager.gnome.enable = false;

  # Configure keymap in X11
  services.xserver.enable = true;
  services.xserver.xkb = {
    layout = "us,ru";
    variant = "";
    # alt+shift и super+space. В XKB группа Super называется win:
    # варианта grp:super_space_toggle не существует.
    options = "grp:alt_shift_toggle,grp:win_space_toggle";
  };

  # ly — TUI-гритер на tty1 вместо SDDM. Оформление — графитовая палитра rice-gray:
  # цвета в формате 0xSSRRGGBB (SS — биты стиля: bold/underline/..., RR GG BB — RGB).
  services.displayManager.ly = {
    enable = true;
    settings = {
      # Фон #121212, текст #C8C8C8, рамка #2E2E2E, ошибка — красный с bold
      bg = "0x00121212";
      fg = "0x00C8C8C8";
      border_fg = "0x002E2E2E";
      error_fg = "0x01E06C75";
      # Часы справа сверху, как в райсе; батарейка слева сверху
      clock = "%H:%M";
      battery_id = "BAT0";
      # Точка вместо звёздочки в поле пароля
      asterisk = "0x2022";
      numlock = true;
      blank_box = true;
    };
  };

  # KDE Plasma 6
  services.desktopManager.plasma6.enable = true;

  # Глобальный GTK_THEME убран: он перекрывал тему, которую Monolith
  # (Settings → Colours) пишет в settings.ini/gtk.css и gsettings.
  # Тёмная база остаётся в декларативных gtk settings.ini/dconf, а для Plasma
  # отдельный env-скрипт сессии (см. modules/home/theme.nix), чтобы она не
  # навязывала светлую Breeze остальным приложениям.

  # Hyprlock (экран блокировки)
  programs.hyprlock.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
    config.niri = {
      default = [ "gnome" "gtk" ];
      "org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
      "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
      "org.freedesktop.impl.portal.Access" = [ "gtk" ];
    };
  };
}
