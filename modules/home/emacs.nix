{ pkgs, ... }:

{
  programs.emacs = {
    enable = true;

    # emacs-pgtk идеально подходит для Wayland (Niri, Hyprland, Sway)
    package = pkgs.emacs-pgtk;

    # Пакеты, устанавливаемые декларативно через Nix
    extraPackages = epkgs: with epkgs; [
      # Тема оформления и иконки
      doom-themes
      nerd-icons

      # Современный стек автодополнения и поиска (Vertico + Orderless + Marginalia)
      vertico
      orderless
      marginalia

      # Поддержка Nix и Git
      nix-mode
      magit

      # Подсказки по горячим клавишам
      which-key
    ];

    # Базовая конфигурация (запишется в ~/.config/emacs/init.el или ~/.emacs.d/init.el)
    extraConfig = ''
      ;; Убираем лишние элементы интерфейса
      (setq inhibit-startup-message t)
      (tool-bar-mode -1)
      (menu-bar-mode -1)
      (scroll-bar-mode -1)

      ;; Номера строк (относительные, удобно для навигации)
      (global-display-line-numbers-mode 1)
      (setq display-line-numbers-type 'relative)

      ;; Шрифт (убедитесь, что он установлен в системе)
      (set-face-attribute 'default nil :font "JetBrainsMono Nerd Font" :height 110)

      ;; Тема оформления
      (load-theme 'doom-one t)

      ;; Включаем современные дополнения из extraPackages
      (vertico-mode 1)
      (marginalia-mode 1)
      (which-key-mode 1)

      ;; Нечеткий поиск в минибуфере (Orderless)
      (setq completion-styles '(orderless basic)
            completion-category-defaults nil
            completion-category-overrides '((file (styles partial-completion))))

      ;; Сохраняем историю команд и файлов между сессиями
      (savehist-mode 1)
      (recentf-mode 1)

      ;; Не засоряем директории файлами бэкапов (~) и автосохранений (#)
      (setq make-backup-files nil)
      (setq auto-save-default nil)

      ;; Быстрый вызов Magit по C-x g
      (global-set-key (kbd "C-x g") 'magit-status)
    '';
  };

  # Запускаем Emacs в фоновом режиме (демон), чтобы он открывался мгновенно
  services.emacs = {
    enable = true;
    defaultEditor = false; # Убираем конфликт с Vim
    client.enable = true;
  };

}
