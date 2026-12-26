{ pkgs, lib, ... }:

let
  seed = import ./lib/seed-file.nix { inherit pkgs; };

  # Writable baselines for the GTK files Monolith changes from Settings -> Colours.
  # They are copied out of the store by `seed` (see lib/seed-file.nix), so a Home Manager
  # activation keeps Monolith edits unless the declarative content itself changes.
  gtk3Settings = pkgs.writeText "gtk-3.0-settings.ini" (
    lib.concatStringsSep "\n" [
      "[Settings]"
      "gtk-application-prefer-dark-theme=true"
      "gtk-cursor-theme-name=Bibata-Modern-Ice"
      "gtk-cursor-theme-size=24"
      "gtk-decoration-layout=icon:minimize,maximize,close"
      "gtk-font-name=JetBrainsMono Nerd Font 10"
      "gtk-icon-theme-name=Colloid-Dark"
      "gtk-theme-name=adw-gtk3-dark"
    ] + "\n"
  );
  gtk4Settings = pkgs.writeText "gtk-4.0-settings.ini" (
    lib.concatStringsSep "\n" [
      "[Settings]"
      "gtk-application-prefer-dark-theme=true"
      "gtk-cursor-theme-name=Bibata-Modern-Ice"
      "gtk-cursor-theme-size=24"
      "gtk-decoration-layout=icon:minimize,maximize,close"
      "gtk-font-name=JetBrainsMono Nerd Font 10"
      "gtk-icon-theme-name=Colloid-Dark"
    ] + "\n"
  );
  gtkCssEmpty = pkgs.writeText "gtk-empty.css" "";
in

{
  # Тёмная тема для GTK/Qt приложений — в тон waybar и driftwm (Tokyo Night)
  gtk = {
    enable = true;
    # Files under ~/.config/gtk-{3,4}.0 are seeded writable below: Monolith's App colours
    # rewrites them and writes a Monolith theme slot in ~/.local/share/themes.
    gtk3.enable = false;
    gtk4.enable = false;

    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };

    # Единый шрифт для всех gtk-приложений (как в foot)
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 10;
    };

    iconTheme = {
      name = "Colloid-Dark";
      package = pkgs.colloid-icon-theme;
    };

    cursorTheme = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-cursor-theme-name = "Bibata-Modern-Ice";
      gtk-cursor-theme-size = 24;
      gtk-decoration-layout = "icon:minimize,maximize,close";
    };

    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-cursor-theme-name = "Bibata-Modern-Ice";
      gtk-cursor-theme-size = 24;
      gtk-decoration-layout = "icon:minimize,maximize,close";
    };

    # gtk4.theme = null — libadwaita слушает color-scheme из dconf выше
  };

  # Plasma when it starts: force its GTK apps dark without setting GTK_THEME
  # globally (a global value would block Monolith's own GTK colour theme in
  # niri/driftwm). Plasma sources *.sh from this directory at login.
  xdg.configFile."plasma-workspace/env/gtk-dark.sh".text = ''
    export GTK_THEME=adw-gtk3-dark
  '';

  # gtk.css и settings.ini в ~/.config/gtk-{3,4}.0 — живые файлы, а не симлинки в
  # стор: их переписывает Monolith (Settings -> Colours / App colours). Начальное
  # содержимое декларативно задаётся ниже и обновляется только при изменении Nix.
  home.activation.monolithGtkFiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${seed}/bin/monolith-nix-seed ${gtk3Settings} "$HOME/.config/gtk-3.0/settings.ini"
    run ${seed}/bin/monolith-nix-seed ${gtk4Settings} "$HOME/.config/gtk-4.0/settings.ini"
    run ${seed}/bin/monolith-nix-seed ${gtkCssEmpty} "$HOME/.config/gtk-3.0/gtk.css"
    run ${seed}/bin/monolith-nix-seed ${gtkCssEmpty} "$HOME/.config/gtk-4.0/gtk.css"
  '';

  # ~/.gtkrc-2.0 генерирует сам HM (тема/курсор/шрифт gtk2), но Plasma
  # (kde-gtk-config) при входе в свою сессию затирает симлинк обычным
  # файлом. Без force следующая активация пытается забэкапить его в
  # .gtkrc-2.0.backup, натыкается на старый бэкап и падает целиком —
  # вместе с ней не раскладываются вообще все файлы HM (было 2025-12-14).
  gtk.gtk2.force = true;

  home.pointerCursor = {
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # libadwaita (GNOME Settings и т.п.) слушает color-scheme через dconf
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "adw-gtk3-dark";
      icon-theme = "Colloid-Dark";
      cursor-theme = "Bibata-Modern-Ice";
      cursor-size = 24;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "adwaita";
    style.name = "adwaita-dark";
  };
}
