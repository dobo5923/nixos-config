{ pkgs, ... }:

{
  # rice-amber — ретро-райс: X11-сессия openbox (янтарный фосфор, без
  # панели: conky + stalonetray + root-меню, без композитора).
  # Конфиги и скрипты — в modules/home/rice-amber.nix. С rice-gray не
  # конфликтует: это отдельная запись сессии в ly.
  services.xserver.windowManager.openbox.enable = true;

  # Пиксельный шрифт терминала, карточки и меню.
  fonts.packages = with pkgs; [ terminus_font ];

  environment.systemPackages = with pkgs; [
    # терминал, лаунчер, трей, хоткеи
    # (sxhkd нужен в PATH: autostart openbox зовёт его без полного пути,
    # а bspwm-модуль даёт свой sxhkd только bspwm-сессии)
    rxvt-unicode
    dmenu
    stalonetray
    sxhkd

    # карточка системы, уведомления
    conky
    dunst
    libnotify

    # медиа-клавиши, скриншоты, блокировка
    playerctl
    maim
    slop
    xclip
    xdotool
    i3lock
    brightnessctl

    # базовые X-утилиты сессии
    xorg.xrdb
    xorg.xsetroot
    xorg.xset
    feh

    # трей и настройка железа (частично дублируют rice-gray — nix
    # дедуплицирует)
    networkmanagerapplet
    blueman
    pasystray
    udiskie
    pavucontrol
  ];
}
