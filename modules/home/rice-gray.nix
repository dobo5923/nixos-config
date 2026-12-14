{ ... }:

let
  # Статические конфиги X11-райса: bspwm, sxhkd, polybar, picom, rofi,
  # dunst, kitty, fastfetch, обои и скрипты трея/меню.
  assets = ./assets/rice-gray;
in
{
  xdg.configFile = {
    # Весь райс одним каталогом: скрипты и polybar ссылаются на
    # ~/.config/rice-gray/..., поэтому структура должна сохраняться.
    "rice-gray".source = assets;

    # Пути, которые программы ищут сами.
    "bspwm/bspwmrc".source = assets + "/bspwm/bspwmrc";
    "sxhkd/sxhkdrc".source = assets + "/sxhkd/sxhkdrc";
    "kitty-grey/kitty.conf".source = assets + "/kitty.conf";
  };
}
