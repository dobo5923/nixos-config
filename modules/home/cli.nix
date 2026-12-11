{ pkgs, ... }:

{
  # GitHub CLI — авторизация и создание репозиториев
  home.packages = with pkgs; [
    gh
  ];

  # 4. Просмотрщик файлов bat
  programs.bat = {
    enable = true;
    config = {
      theme = "TwoDark";
      style = "numbers,changes,header";
    };
  };

  # 5. Классический Vim как быстрый блокнот с буфером Wayland
  programs.vim = {
    enable = true;
    packageConfigurable = pkgs.vim-full;
    defaultEditor = true;
    settings = {
      number = true;
      relativenumber = true;
      tabstop = 4;
      shiftwidth = 4;
      expandtab = true;
      ignorecase = true;
      smartcase = true;
      mouse = "a";
    };
    extraConfig = ''
      set nocompatible
      syntax on
      filetype plugin indent on
      set backspace=indent,eol,start
      set autoindent
      set incsearch
      set hlsearch
      set laststatus=2
      set scrolloff=8
      set noswapfile
      set clipboard=unnamedplus

      vnoremap <C-c> :w !wl-copy<CR><CR>
      nnoremap <leader>p :r !wl-paste -n<CR>
    '';
  };

}
