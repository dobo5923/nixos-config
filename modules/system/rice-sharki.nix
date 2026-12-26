{ pkgs, ... }:

let
  # Отдельная Wayland-сессия в ly: тот же niri, но с конфигом Sharki.
  # NIRI_CONFIG экспортируется до niri-session; после выхода переменная
  # убирается из systemd --user, чтобы обычная сессия niri не унаследовала
  # райсовый конфиг.
  sessionScript = pkgs.writeShellScript "niri-sharki-session" ''
    set -u

    export NIRI_CONFIG="$HOME/.config/rice-sharki/config.kdl"
    export XDG_SESSION_DESKTOP="niri-sharki"
    export XDG_CURRENT_DESKTOP="niri"
    export XDG_SESSION_TYPE="wayland"
    export GTK_THEME="adw-gtk3"
    export QT_QPA_PLATFORM="wayland;xcb"
    export MOZ_ENABLE_WAYLAND="1"
    export YAZI_CONFIG_HOME="$HOME/.config/rice-sharki/yazi"

    niri-session "$@"
    status=$?

    systemctl --user unset-environment \
      NIRI_CONFIG XDG_SESSION_DESKTOP XDG_CURRENT_DESKTOP \
      XDG_SESSION_TYPE YAZI_CONFIG_HOME 2>/dev/null || true
    exit "$status"
  '';

  sessionPackage = pkgs.runCommand "niri-sharki-session" {
    passthru.providedSessions = [ "niri-sharki" ];
  } ''
    mkdir -p "$out/bin" "$out/share/wayland-sessions"
    install -m755 ${sessionScript} "$out/bin/niri-sharki-session"

    cat > "$out/share/wayland-sessions/niri-sharki.desktop" <<EOF
    [Desktop Entry]
    Name=Niri Sharki
    Comment=Light pixel rice (Sharki) on niri
    Exec=$out/bin/niri-sharki-session
    Type=Application
    DesktopNames=niri;niri-sharki
    EOF
  '';
in
{
  # Сессия появляется в ly рядом с обычной Niri.
  services.displayManager.sessionPackages = [ sessionPackage ];

  # Пиксельный шрифт бара, карточек и меню.
  fonts.packages = [ pkgs.cozette ];

  # Уведомления, bluetooth и автоподключение флешек (часть уже включена
  # rice-gray, NixOS дедуплицирует модули).
  services.blueman.enable = true;
  services.udisks2.enable = true;

  environment.systemPackages = with pkgs; [
    # терминал, лаунчер, бар, уведомления, блокировка
    alacritty
    rofi
    waybar
    mako
    swaylock
    libnotify

    # рабочий стол, обои, меню
    awww
    yazi
    cava
    fastfetch
    fuzzel

    # медиа, скриншоты, буфер, железо
    playerctl
    grim
    slurp
    wl-clipboard
    brightnessctl
    pavucontrol
    blueman
    networkmanagerapplet
    pasystray
    udiskie
    polkit_gnome
  ];
}
