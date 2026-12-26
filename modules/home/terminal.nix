{ pkgs, ... }:

{
  # Терминал по умолчанию для exec-terminal и программ, читающих $TERMINAL.
  home.sessionVariables.TERMINAL = "foot";

  # 6. Терминал foot (Tokyo Night)
  programs.foot = {
    enable = true;
    settings = {
      main = {
        shell = "${pkgs.zsh}/bin/zsh";
        font = "JetBrainsMono Nerd Font:size=11";
        pad = "12x12 center";
        dpi-aware = "no";
        # Цвета Monolith (Settings → Colours) пишутся в colors.ini; файл создаётся при активации.
        include = "~/.config/foot/colors.ini";
      };

      cursor = {
        style = "beam";
        blink = "yes";
      };

      # CSD foot: цвета в формате AARRGGBB (foot 1.28)
      csd = {
        preferred = "client";
        size = 26;
        color = "ff1a1b26";
        font = "JetBrainsMono Nerd Font:size=10";
        "hide-when-maximized" = true;
        "double-click-to-maximize" = true;
        "border-width" = 1;
        "border-color" = "ff2a2e42";
        "button-width" = 24;
        "button-color" = "ffc0caf5";
        "button-minimize-color" = "ff9ece6a";
        "button-maximize-color" = "ffe0af68";
        "button-close-color" = "fff7768e";
      };

      colors-dark = {
        alpha = 0.78;
        alpha-mode = "default"; # делает прозрачным именно фон терминала, оставляя текст четким
        background = "1a1b26";
        foreground = "c0caf5";
        cursor = "1a1b26 c0caf5";

        ## Обычные цвета (Normal)
        regular0 = "15161e"; # black
        regular1 = "f7768e"; # red
        regular2 = "9ece6a"; # green
        regular3 = "e0af68"; # yellow
        regular4 = "7aa2f7"; # blue
        regular5 = "bb9af7"; # magenta
        regular6 = "7dcfff"; # cyan
        regular7 = "a9b1d6"; # white

        ## Яркие цвета (Bright)
        bright0 = "414868"; # bright black
        bright1 = "f7768e"; # bright red
        bright2 = "9ece6a"; # bright green
        bright3 = "e0af68"; # bright yellow
        bright4 = "7aa2f7"; # bright blue
        bright5 = "bb9af7"; # bright magenta
        bright6 = "7dcfff"; # bright cyan
        bright7 = "c0caf5"; # bright white

        ## Выделение и поиск
        selection-foreground = "c0caf5";
        selection-background = "283457";
        search-box-no-match = "15161e f7768e";
        search-box-match = "c0caf5 3d59a1";
      };
    };
  };
}
