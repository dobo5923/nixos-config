{ pkgs, ... }:

{
  programs.firefox.enable = true;
programs.monolith.niriConfig = false;
programs.monolith.browser = false;
  # Zapret — обход блокировок (Discord / YouTube)
  services.zapret-rust.enable = true;
  # Throne (прокси-клиент). Без жёсткого "-platform wayland": флаг CLI сильнее
  # QT_QPA_PLATFORM и ломал Qt-приложение в X11-сессиях (bspwm), где Wayland-
  # дисплея нет. Платформа задаётся по сессиям: wayland;xcb в driftwm/niri/hyprland.
  programs.throne = {
    enable = true;
    tunMode.enable = true;
    package = pkgs.throne;
  };
}
