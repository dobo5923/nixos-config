{ pkgs, inputs, ... }:

let
  # Патчи Monolith для niri и xwayland-satellite (niri extras + HDMI underscan):
  # кнопка сворачивания, тайлинг перетаскиванием к краю, перенос окна между
  # экранами, underscan для ТВ и кнопки X11-окон. Собраны под niri 26.04 и
  # xwayland-satellite 0.8.3 из flake-input'а monolith.
  monolithPatches = "${inputs.monolith.outPath}/monolith/patches";
in
{
  # Оверлей только для niri: wayvr зависит от xwayland-satellite, поэтому его
  # не трогаем глобально (пропатченный xwayland-satellite кладётся в home.packages
  # с hiPrio в modules/home/niri.nix).
  nixpkgs.overlays = [
    (final: prev: {
      niri = prev.niri.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          "${monolithPatches}/niri-minimize.patch"
          "${monolithPatches}/niri-drag-edges.patch"
          "${monolithPatches}/niri-move-across-monitors.patch"
          "${monolithPatches}/niri-move-shrink.patch"
          "${monolithPatches}/niri-underscan.patch"
        ];
      });
    })
  ];

  # Оконные менеджеры / композиторы
  programs.niri.enable = true;

  # Infinite-canvas композитор
  programs.driftwm.enable = true;
}
