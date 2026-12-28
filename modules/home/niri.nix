{ config, lib, pkgs, inputs, ... }:

let
  seed = import ./lib/seed-file.nix { inherit pkgs; };
  monolithPatches = "${inputs.monolith.outPath}/monolith/patches";
  # Патч Monolith для xwayland-satellite: кнопки сворачивания/разворачивания
  # X11-окон (Steam и т.п.) в Desktop mode. hiPrio перекрывает обычный
  # xwayland-satellite, который тянет home-модуль driftwm.
  xwaylandSatellitePatched = pkgs.xwayland-satellite.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      "${monolithPatches}/xwayland-satellite-wm-buttons.patch"
    ];
  });
in
{
  home.packages = [ (lib.hiPrio xwaylandSatellitePatched) ];

  # niri управляется из Home Manager, но Monolith (Settings -> Displays / Windows /
  # Keyboard shortcuts / Animations) должен уметь менять его конфиг на лету.
  # Поэтому декларативные файлы из репозитория копируются при активации в живые
  # файлы ~/.config/niri (не симлинки в стор): правки из Monolith сохраняются,
  # пока соответствующий файл в Nix не изменён. При изменении Nix-файла старый
  # живой вариант остаётся рядом как *.before-nix.
  #
  # Это полный niri-конфиг Monolith (config.kdl + config/{env,input,output,
  # workspaces,layout,autostart,keybinds,rules}.kdl): все клавиши, правила,
  # окружение, анимации и автозапуск шелла — как в эталонной поставке Monolith.
  home.activation.monolithNiri = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${seed}/bin/monolith-nix-seed ${./niri/config.kdl} "$HOME/.config/niri/config.kdl"
    run ${seed}/bin/monolith-nix-seed ${./niri/config/env.kdl} "$HOME/.config/niri/config/env.kdl"
    run ${seed}/bin/monolith-nix-seed ${./niri/config/input.kdl} "$HOME/.config/niri/config/input.kdl"
    run ${seed}/bin/monolith-nix-seed ${./niri/config/output.kdl} "$HOME/.config/niri/config/output.kdl"
    run ${seed}/bin/monolith-nix-seed ${./niri/config/workspaces.kdl} "$HOME/.config/niri/config/workspaces.kdl"
    run ${seed}/bin/monolith-nix-seed ${./niri/config/layout.kdl} "$HOME/.config/niri/config/layout.kdl"
    run ${seed}/bin/monolith-nix-seed ${./niri/config/autostart.kdl} "$HOME/.config/niri/config/autostart.kdl"
    run ${seed}/bin/monolith-nix-seed ${./niri/config/keybinds.kdl} "$HOME/.config/niri/config/keybinds.kdl"
    run ${seed}/bin/monolith-nix-seed ${./niri/config/rules.kdl} "$HOME/.config/niri/config/rules.kdl"
    # Этот файл генерирует сам Monolith (Theme -> Effects / Desktop mode); при первом
    # запуске создаём пустой, чтобы include в config.kdl всегда был валиден.
    if [ ! -e "$HOME/.config/niri/config/monolith-shell.kdl" ]; then
      ${pkgs.coreutils}/bin/install -Dm644 /dev/null "$HOME/.config/niri/config/monolith-shell.kdl"
    fi
  '';
}
