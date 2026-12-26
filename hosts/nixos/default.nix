{ ... }:

{
  imports = [
    ./hardware-configuration.nix

    ../../modules/system/boot.nix
    ../../modules/system/nix.nix
    ../../modules/system/networking.nix
    ../../modules/system/locale.nix
    ../../modules/system/users.nix
    ../../modules/system/audio.nix
    ../../modules/system/hardware.nix
    ../../modules/system/desktop.nix
    ../../modules/system/wm.nix
    ../../modules/system/rice-gray.nix
    ../../modules/system/rice-amber.nix
    ../../modules/system/rice-sharki.nix
    ../../modules/system/rice-caelestia.nix
    ../../modules/system/programs.nix
    ../../modules/system/services.nix
    ../../modules/system/fonts.nix
    ../../modules/system/packages.nix
    ../../modules/system/psvr.nix
  ];

  # This option defines the first version of NixOS you have installed on this
  # particular machine. Do NOT change it after the initial install.
  system.stateVersion = "26.05";
}
