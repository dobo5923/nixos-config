{ ... }:

{
  # 1. Zsh с подсказками и подсветкой синтаксиса
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ll = "ls -la";
      cat = "bat --paging=never";
      v = "vim";
      ff = "fastfetch";
    };

    initContent = ''
      # Общая подсказка после успешного применения: файлы застейджены,
      # но не закоммичены — коммит и пуш делает ship.
      hint_changes() {
        git -C "$1" diff --cached --quiet ||
          print "📝 изменения застейджены — ship \"сообщение\" закоммитит и выгрузит"
      }

      # rebuild: обновляет лок, индексирует изменения и собирает систему.
      # Коммит не делает: история не засоряется wip — для этого есть ship.
      rebuild() {
        local repo="$HOME/nixos-config"
        nix flake lock "$repo" || return
        git -C "$repo" add -A || return
        sudo nixos-rebuild switch --flake "$repo#nixos" "$@" &&
          hint_changes "$repo"
      }

      # hm: применить только Home Manager (без sudo и nixos-rebuild).
      # Собирает activationPackage из того же флейка и запускает activate
      # от текущего пользователя — конфиги, темы, niri/foot и т.п.
      hm() {
        local repo="$HOME/nixos-config"
        nix flake lock "$repo" || return
        git -C "$repo" add -A || return
        local out
        out=$(nix build "$repo#nixosConfigurations.nixos.config.home-manager.users.dobo.home.activationPackage" \
          --no-link --print-out-paths) || return
        "$out/activate" && hint_changes "$repo"
      }

      # ship: закоммитить и выгрузить конфиг на GitHub.
      #   ship                — сообщение с датой
      #   ship "сообщение"    — своё сообщение
      #   shipit / gitup      — то же самое
      ship() {
        local repo="$HOME/nixos-config"
        local msg="$*" branch url ahead
        [ -n "$msg" ] || msg="config: $(date '+%F %H:%M')"

        git -C "$repo" rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
          print -u2 "ship: $repo — не git-репозиторий"
          return 1
        }

        git -C "$repo" add -A || return

        if git -C "$repo" diff --cached --quiet; then
          print "📦 новых изменений нет"
        else
          git -C "$repo" diff --cached --stat | tail -n 6
          print -n "📦 коммичу: $msg ... "
          git -C "$repo" commit -qm "$msg" || { print "ошибка"; return 1 }
          print "ok"
        fi

        branch=$(git -C "$repo" symbolic-ref --quiet --short HEAD) || {
          print -u2 "ship: detached HEAD"
          return 1
        }
        url=$(git -C "$repo" remote get-url origin 2>/dev/null) || {
          print -u2 "ship: нет remote origin"
          return 1
        }

        # Если ветка на GitHub ушла вперёд — аккуратно подтянуть её.
        git -C "$repo" fetch --quiet origin "$branch" 2>/dev/null
        if git -C "$repo" rev-parse --verify --quiet "origin/$branch" >/dev/null &&
           ! git -C "$repo" merge-base --is-ancestor "origin/$branch" HEAD; then
          print "⬇️  origin/$branch ушёл вперёд, делаю rebase"
          git -C "$repo" pull --rebase --autostash --quiet origin "$branch" || {
            print -u2 "ship: rebase не прошёл — разруливай конфликты вручную"
            return 1
          }
        fi

        ahead=$(git -C "$repo" rev-list --count "origin/$branch..HEAD" 2>/dev/null) || ahead=1
        if [ "$ahead" -eq 0 ]; then
          print "✅ уже всё на GitHub: $url"
          return 0
        fi

        if git -C "$repo" push --quiet -u origin "$branch"; then
          print "🚀 $(git -C "$repo" rev-parse --short HEAD) → $url ($branch)"
          command -v notify-send >/dev/null 2>&1 &&
            notify-send -a ship "Конфиг на GitHub 🚀" "$branch: $(git -C "$repo" log -1 --pretty=%s)"
          return 0
        fi

        print -u2 "ship: push не прошёл (сеть/авторизация?)"
        command -v notify-send >/dev/null 2>&1 &&
          notify-send -u critical -a ship "ship: push не прошёл" "Проверь git status и сеть"
        return 1
      }

      alias shipit='ship'
      alias gitup='ship'

      bindkey "^[[1;5C" forward-word
      bindkey "^[[1;5D" backward-word
      bindkey "^[[H" beginning-of-line
      bindkey "^[[F" end-of-line
      bindkey "^[[3~" delete-char
    '';
  };

  # 2. Приглашение Starship — Tokyo Night Glass
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      add_newline = true;
      format = "[╭─](bold #7aa2f7)$username$hostname[in ](bold #565f89)$directory$git_branch$git_status$nix_shell$cmd_duration$fill$time\n[╰─](bold #7aa2f7)$character ";
      username = {
        show_always = false;
        style_user = "bold #c8d3f5";
        style_root = "bold #f7768e";
        format = "[$user]($style) ";
      };
      hostname = {
        ssh_only = false;
        style = "bold #7dcfff";
        format = "[@$hostname]($style) ";
      };
      directory = {
        style = "bold #bb9af7";
        truncation_length = 3;
        truncation_symbol = "…/";
        substitutions = {
          "Documents" = "󰈙";
          "Downloads" = "";
          "Music" = "󰝚";
          "Pictures" = "";
          "nixos-config" = "❄ nixos-config";
        };
      };
      git_branch = {
        style = "bold #7dcfff";
        symbol = " ";
        format = "[$symbol$branch]($style) ";
      };
      git_status = {
        style = "bold #e0af68";
        format = "[$all_status$ahead_behind]($style) ";
      };
      nix_shell = {
        style = "bold #7aa2f7";
        symbol = "❄ ";
        format = "[$symbol$state]($style) ";
      };
      cmd_duration = {
        style = "bold #737aa2";
        format = "[$duration]($style) ";
        show_milliseconds = false;
      };
      fill = {
        symbol = " ";
        style = "#3b4261";
      };
      time = {
        disabled = false;
        time_format = "%H:%M";
        style = "bold #737aa2";
        format = "[$time]($style)";
      };
      character = {
        success_symbol = "[❯](bold #bb9af7)";
        error_symbol = "[❯](bold #f7768e)";
        vimcmd_symbol = "[❮](bold #9ece6a)";
      };
    };
  };

  # 3. Нечеткий поиск по истории команд (Ctrl + R)
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };
}
