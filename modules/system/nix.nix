{ pkgs, ... }:

{
  # Включаем Flakes и новый CLI nix
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # nix-ld — запуск неупакованных динамических бинарников
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    fetch
    zlib
    zstd
    stdenv.cc.cc
    curl
    openssl
    attr
    libssh
    bzip2
    libxml2
    acl
    libsodium
    util-linux
    xz
    systemd
  ];
}
