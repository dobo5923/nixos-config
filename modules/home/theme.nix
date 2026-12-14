{ pkgs, ... }:

{
  # Тёмная тема для GTK/Qt приложений — в тон waybar и driftwm (Tokyo Night)
  gtk = {
    enable = true;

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

  # gtk.css в ~/.config/gtk-{3,4}.0 раньше генерировали matugen (с чужими
  # путями /home/machado в конфиге) и Plasma — её Breeze Light делал все
  # gtk-приложения светлыми поверх adw-gtk3-dark. Держим файлы пустыми:
  # цвета целиком даёт тёмная тема. Вернуть matugen — удалить эти строки.
  xdg.configFile."gtk-3.0/gtk.css".text = "";
  xdg.configFile."gtk-4.0/gtk.css".text = "";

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
