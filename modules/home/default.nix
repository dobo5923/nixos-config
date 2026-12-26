{ pkgs, ... }:

{
  imports = [
    ./shell.nix
    ./monolith.nix
    ./cli.nix
    ./terminal.nix
    ./hyprland.nix
    ./waybar.nix
    ./theme.nix
    ./niri.nix
    ./driftwm.nix
    ./rice-gray.nix
    ./rice-amber.nix
    ./rice-sharki.nix
    ./rice-caelestia.nix
    ./emacs.nix
    ./dotfiles.nix
    ./psvr.nix
  ];

  home.username = "dobo";
  home.homeDirectory = "/home/dobo";
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
      (python3.withPackages (ps: with ps; [
          tkinter
          # сюда можно дописать другие пакеты, например: requests, numpy
        ]))
    nerd-fonts.jetbrains-mono
  ];
}
