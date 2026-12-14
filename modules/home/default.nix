{ pkgs, ... }:

{
  imports = [
    ./shell.nix
    ./cli.nix
    ./terminal.nix
    ./hyprland.nix
    ./waybar.nix
    ./theme.nix
    ./niri.nix
    ./driftwm.nix
    ./rice-gray.nix
    ./rice-amber.nix
    ./emacs.nix
    ./dotfiles.nix
  ];

  home.username = "dobo";
  home.homeDirectory = "/home/dobo";
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];
}
