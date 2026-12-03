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
    options = "grp:alt_shift_toggle,super_space_toggle"; # Switch using Alt + Shift
  };

  # SDDM
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;

  # KDE Plasma 6
  services.desktopManager.plasma6.enable = true;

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
