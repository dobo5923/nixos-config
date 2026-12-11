{ ... }:

{
  # Hyprland 0.57 читает hyprland.lua (новый Lua-конфиг).
  xdg.configFile."hypr/hyprland.lua".source = ./hypr/hyprland.lua;

  # Уведомления
  xdg.configFile."mako/config".source = ./hypr/mako.conf;
}
