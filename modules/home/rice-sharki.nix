{ ... }:

let
  # Статические конфиги светлого райса Sharki: niri, waybar, alacritty,
  # rofi, mako, swaylock, fastfetch-logo, yazi, cava, обои и скрипты.
  # Всё лежит в ~/.config/rice-sharki — существующие райсы не затрагиваются.
  assets = ./assets/rice-sharki;
in
{
  xdg.configFile = {
    # Весь райс одним каталогом: скрипты и конфиги ссылаются на
    # ~/.config/rice-sharki/..., поэтому структура должна сохраняться.
    "rice-sharki".source = assets;
  };
}
