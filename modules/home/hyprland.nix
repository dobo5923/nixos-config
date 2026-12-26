{ lib, pkgs, ... }:

let
  seed = import ./lib/seed-file.nix { inherit pkgs; };
in
{
  # Hyprland 0.57 reads hyprland.lua. Keep it writable-seeded (not a store symlink):
  # `monolith hyprland on` и Settings дописывают в него include и ключи, а правки
  # из Nix применяются при изменении этого файла (старый live — *.before-nix).
  home.activation.monolithHyprland = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${seed}/bin/monolith-nix-seed ${./hypr/hyprland.lua} "$HOME/.config/hypr/hyprland.lua"
  '';

  # Уведомления
  xdg.configFile."mako/config".source = ./hypr/mako.conf;
}
