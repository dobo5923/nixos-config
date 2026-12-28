{ pkgs,inputs,config,lib, ... }:

{
    nixpkgs.config.permittedInsecurePackages = [
                    "ventoy-qt5-1.1.18"
                  ];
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
    jdk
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
    ventoy-full-qt
    # --- Wayland / десктоп-утилиты ---
    wofi
    fuzzel
    swww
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
    # Патч Monolith: кнопки сворачивания/разворачивания X11-окон в Desktop mode
    # (та же версия, что и в home/niri.nix; wayvr не пересобирается — без оверлея).
    (lib.hiPrio (pkgs.xwayland-satellite.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ "${inputs.monolith.outPath}/monolith/patches/xwayland-satellite-wm-buttons.patch" ];
    })))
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
