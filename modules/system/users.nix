{ pkgs, ... }:

{
  # Разрешаем Zsh как системную оболочку для пользователя dobo
  programs.zsh.enable = true;

  users.users."dobo" = {
    isNormalUser = true;
    description = "Dobo";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "dialout" ];
    packages = with pkgs; [
      # thunderbird
    ];
  };
}
