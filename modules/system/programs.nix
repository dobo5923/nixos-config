{ pkgs, inputs, ... }:

let
  # Тот же патч Monolith, что и в home/driftwm.nix: обои DriftWM двигаются с камерой.
  monolithCompat = import ../lib/monolith-compat.nix {
    inherit pkgs;
    monolith = inputs.monolith.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };
in
{
  programs.monolith.package = monolithCompat;
  programs.firefox.enable = true;
  # niri — полноценный представитель Monolith: системный /etc/niri — эталонный
  # конфиг Monolith (niriConfig = true по умолчанию), а в ~/.config/niri
  # Home Manager раскладывает его полную копию (config.kdl + config/*.kdl).
  # LibreWolf не ставим: Mod+B открывает браузер по умолчанию (Firefox).
  programs.monolith.browser = false;

  # Monolith Phone (Settings → Devices → Phone) и Mission Center из его панели:
  # модуль Monolith на NixOS не ставит scrcpy/adb и mission-center.
  environment.systemPackages = with pkgs; [
    scrcpy
    android-tools
    mission-center
  ];

  # Zapret — обход блокировок (Discord / YouTube)
  services.zapret-rust.enable = true;
  # Throne (прокси-клиент). Без жёсткого "-platform wayland": флаг CLI сильнее
  # QT_QPA_PLATFORM и ломал Qt-приложение в X11-сессиях (XFCE), где Wayland-
  # дисплея нет. Платформа задаётся по сессиям: wayland;xcb в driftwm/niri.
  programs.throne = {
    enable = true;
    tunMode.enable = true;
    package = pkgs.throne;
  };
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true; # опционально, но полезно для Wayland
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

}
