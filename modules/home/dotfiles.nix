{ lib, pkgs, ... }:

let
  # Путь к статичным конфигам приложений.
  cfg = ./assets;
  seed = import ./lib/seed-file.nix { inherit pkgs; };
in
{
  # Терминал kitty (конфиг). Тема (current-theme.conf) генерируется
  # matugen и остаётся вне nix. kitty.conf — живая записываемая копия
  # декларативной базы: Monolith (Settings -> Colours, Desktop mode на niri)
  # дописывает в неё include-строки, поэтому симлинк в стор не подходит.
  xdg.configFile."kitty/themes".source = cfg + "/kitty/themes";
  home.activation.monolithKittyConf = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${seed}/bin/monolith-nix-seed ${cfg + "/kitty/kitty.conf"} "$HOME/.config/kitty/kitty.conf"
    if [ ! -e "$HOME/.config/kitty/monolith-desktop.conf" ]; then
      ${pkgs.coreutils}/bin/install -Dm644 /dev/null "$HOME/.config/kitty/monolith-desktop.conf"
    fi
  '';

  # Alacritty целиком (конфиг, цвета, тема noctalia)
  xdg.configFile."alacritty".source = cfg + "/alacritty";

  # Fastfetch: каталог должен быть живым (не симлинком в стор), потому что Monolith
  # переписывает config.jsonc и monolith-*.jsonc из Settings -> Fastfetchlings.
  # Декларативные файлы копируются в ~/.config/fastfetch при активации; если Nix-файл
  # не менялся, правки Monolith сохраняются.
  home.activation.monolithFastfetchFiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -L "$HOME/.config/fastfetch" ]; then
      ${pkgs.coreutils}/bin/rm -f "$HOME/.config/fastfetch"
    fi
    ${pkgs.coreutils}/bin/mkdir -p "$HOME/.config/fastfetch"
    for f in ${cfg + "/fastfetch"}/*; do
      [ -f "$f" ] || continue
      run ${seed}/bin/monolith-nix-seed "$f" "$HOME/.config/fastfetch/$(basename "$f")"
    done
  '';

  # btop. Внимание: btop сохраняет настройки из своего UI при выходе —
  # с симлинком из store они не сохранятся, менять конфиг теперь в nix.
  xdg.configFile."btop/btop.conf".source = cfg + "/btop.conf";
  xdg.configFile."btop/themes/monolith-glass.theme".source = cfg + "/btop-themes/monolith-glass.theme";

  # Lazygit
  xdg.configFile."lazygit/config.yml".source = cfg + "/lazygit/config.yml";

  # Fuzzel (colors.ini на всякий случай, хотя fuzzel.ini его не подключает)
  xdg.configFile."fuzzel/fuzzel.ini".source = cfg + "/fuzzel/fuzzel.ini";
  xdg.configFile."fuzzel/colors.ini".source = cfg + "/fuzzel/colors.ini";

  # Swaylock
  xdg.configFile."swaylock/swaylock.conf".source = cfg + "/swaylock/swaylock.conf";

  # SwayNC (схема configSchema.json — от приложения, не переносим)
  xdg.configFile."swaync/config.json".source = cfg + "/swaync/config.json";
  xdg.configFile."swaync/style.css".source = cfg + "/swaync/style.css";
  xdg.configFile."swaync/colors.css".source = cfg + "/swaync/colors.css";

  # Flameshot
  xdg.configFile."flameshot/flameshot.ini".source = cfg + "/flameshot/flameshot.ini";

  # Matugen: шаблоны и конфиг. Обои (wallpapers) и сгенерированные
  # файлы остаются живыми.
  xdg.configFile."matugen/config.toml".source = cfg + "/matugen/config.toml";
  xdg.configFile."matugen/templates".source = cfg + "/matugen/templates";

  # Neovim (LazyVim). lazy-lock.json остаётся живым — его пишет lazy.nvim.
  xdg.configFile."nvim".source = cfg + "/nvim";

  # Fish (второй шелл, используется alacritty). Состояние fish_variables
  # и сгенерированные conf.d остаются живыми.
  xdg.configFile."fish/config.fish".source = cfg + "/fish/config.fish";

  # git: имя/почта + credential-helper через gh из PATH
  # (вместо прибитого пути /nix/store/... из старого ~/.gitconfig).
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "installer";
        email = "installer@gmail.com";
      };
      credential = {
        "https://github.com".helper = [
          ""
          "!gh auth git-credential"
        ];
        "https://gist.github.com".helper = [
          ""
          "!gh auth git-credential"
        ];
      };
    };
  };

  # gh: editor/pager остаются дефолтными, авторизация — в hosts.yml
  # (живой файл, там токены — в nix не переносится).
  xdg.configFile."gh/config.yml".source = cfg + "/gh/config.yml";
}
