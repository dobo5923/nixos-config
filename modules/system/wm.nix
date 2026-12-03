{ pkgs, ... }:

{
  # Оконные менеджеры / композиторы
  programs.niri.enable = true;

  programs.hyprland = {
    enable = true;
    xwayland.enable = true; # Чтобы работали старые программы под X11 (Steam, Discord и др.)
  };

  programs.mangowc = {
    enable = true;
    package = pkgs.mangowc.override { enableXWayland = true; };
  };

  # Infinite-canvas композитор (эксперимент, для души)
  programs.driftwm.enable = true;
}
