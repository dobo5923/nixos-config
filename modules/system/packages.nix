{ pkgs,inputs,config, ... }:

{
  environment.systemPackages = with pkgs; [
    # --- Браузеры / общение ---
    vivaldi
    firefox
    telegram-desktop
    vesktop
    qbittorrent

    # --- Разработка ---
    git
    git-cola
    wget
    lazygit
    opencode
    postman
    nixd
    python3
    rustup
    rust-analyzer
    pkg-config
    openssl
    clang
    gcc
    gnumake
    cmake
    arduino-ide
    arduino-language-server
    rpi-imager
    jetbrains.pycharm
    jetbrains.idea
    jetbrains.rust-rover
    zed-editor
    vim-full
    neovim
    emacs
    tmux
    processing

    # --- Терминалы / шеллы / CLI ---
    kitty
    foot
    alacritty
    fish
    yazi
    htop
    btop
    fastfetch
    pfetch-rs
    ufetch
    cpufetch
    gpufetch
    sl
    usbutils
    inotify-tools
    xdg-utils
    flatpak
    nh
    unar
    # --- Wayland / десктоп-утилиты ---
    waybar
    wofi
    fuzzel
    hyprshot
    swww
    mako
    swaylock
    swaynotificationcenter
    wl-clipboard
    grim
    slurp
    brightnessctl
    wf-recorder
    cliphist
    libnotify
    flameshot
    shutter
    xwayland-satellite
    quickshell
    noctalia
    matugen
    gnome-tweaks
    catfish

    # --- GNOME extensions ---
    gnomeExtensions.user-themes
    gnomeExtensions.dash-to-dock
    gnomeExtensions.blur-my-shell
    gnomeExtensions.just-perfection
    gnomeExtensions.rounded-window-corners-reborn # скругление нижних углов окон

    # --- Темы и иконки ---
    adw-gtk3 # переносит современный стиль libadwaita на старые GTK3 приложения
    colloid-gtk-theme # аккуратная тема с нотками macOS, но в духе Linux
    colloid-icon-theme # скругленные иконки в стиле macOS, но без копирования логотипов Apple
    bibata-cursors # минималистичные курсоры

    # --- Мультимедиа / офис ---
    playerctl
    pavucontrol
    blueman
    libreoffice
    onlyoffice-desktopeditors
    obs-studio
    vlc
    krita
    appimage-run

    # --- Игры / прочее ---
    inputs.quadra.packages.${pkgs.stdenv.hostPlatform.system}.quadra
    lutris
    bottles
    #steam
    epic-games-launcher
    steam-run
    supertuxkart
    cloudflare-warp
    gparted-full
    ryzenadj
  ];
}
