{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    inter
    noto-fonts
    noto-fonts-color-emoji
  ];
}
