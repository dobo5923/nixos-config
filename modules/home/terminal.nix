{ pkgs, ... }:

{
  # Терминал по умолчанию для exec-terminal и программ, читающих $TERMINAL.
  home.sessionVariables.TERMINAL = "kitty";

  # 6. Терминал foot (Tokyo Night Glass, как kitty)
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

      # CSD foot: цвета в формате AARRGGBB (foot 1.28) — в тон Tokyo Storm
      csd = {
        preferred = "client";
        size = 26;
        color = "ff1a1b26";
        font = "JetBrainsMono Nerd Font:size=10";
        "hide-when-maximized" = true;
        "double-click-to-maximize" = true;
        "border-width" = 1;
        "border-color" = "ff3b4261";
        "button-width" = 24;
        "button-color" = "ffc8d3f5";
        "button-minimize-color" = "ff9ece6a";
        "button-maximize-color" = "ffe0af68";
        "button-close-color" = "fff7768e";
      };

      colors-dark = {
        alpha = 0.62;
        alpha-mode = "default"; # прозрачный фон, текст остаётся чётким
        background = "1a1b26";
        foreground = "c8d3f5";
        cursor = "7aa2f7 1a1b26";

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
        bright1 = "ff7a93"; # bright red
        bright2 = "b9f27c"; # bright green
        bright3 = "ff9e64"; # bright yellow
        bright4 = "82aaff"; # bright blue
        bright5 = "c099ff"; # bright magenta
        bright6 = "86e1fc"; # bright cyan
        bright7 = "c8d3f5"; # bright white

        ## Выделение и поиск
        selection-foreground = "c8d3f5";
        selection-background = "33467c";
        search-box-no-match = "1a1b26 f7768e";
        search-box-match = "c8d3f5 33467c";
      };
    };
  };
}
