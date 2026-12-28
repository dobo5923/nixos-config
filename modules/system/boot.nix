{ ... }:

{
  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.extraModprobeConfig = ''
      options snd_hda_intel power_save=0 power_save_controller=N
    '';

  # Dark Liquid Glass boot: quiet kernel + custom Plymouth logo.
  boot.consoleLogLevel = 3;
  boot.kernelParams = [ "quiet" "udev.log_level=3" "vt.global_cursor_default=0" ];
  boot.plymouth = {
    enable = true;
    theme = "bgrt";
    logo = ./plymouth-logo.png;
  };
}
