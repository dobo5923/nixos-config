{ pkgs, ... }:

{
  # graphite — второй райс: X11-сессия bspwm в SDDM рядом с driftwm.
  # Конфиги и скрипты лежат в modules/home/rice-gray.nix.
  services.xserver.windowManager.bspwm.enable = true;

  # Полноценный трей: сеть (nm-applet), bluetooth (blueman-applet),
  # звук (pasystray), флешки (udiskie).
  services.blueman.enable = true;
  services.udisks2.enable = true;

  # Пиксельный шрифт для бара, терминала и меню.
  fonts.packages = [ pkgs.cozette ];

  environment.systemPackages = with pkgs; [
    # окно / бар / композитор
    polybar
    picom
    feh

    # меню, уведомления
    rofi
    dunst
    libnotify

    # карточка системы
    conky

    # медиа-клавиши
    playerctl

    # трей и настройка железа
    networkmanagerapplet
    blueman
    pasystray
    udiskie
    pavucontrol

    # утилиты сессии
    maim
    slop
    xclip
    xdotool
    i3lock
    brightnessctl
  ];
}
