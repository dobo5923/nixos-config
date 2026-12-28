{ pkgs, ... }:

{
  # CUPS (печать)
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      hplip
      foo2zjs
      # gutenprint
    ];
  };
  services.udev.packages = with pkgs; [
    foo2zjs
  ];
  services.xserver = {
    enable = true;
    desktopManager.xfce.enable = true;
  };

  # Трей bluetooth и автомонтирование флешек (раньше включались из rice-*)
  services.blueman.enable = true;
  services.udisks2.enable = true;

  # Питание
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  # Крышка выключена целиком: датчик шумит (ACPI: "The lid device is not
  # compliant to SW_LID") и слал ложные "Lid closed", отчего logind уходил
  # в suspend, а Monolith перед сном штатно показывал свой lock screen.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };
  services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="c821", TEST=="power/control", ATTR{power/control}="on"
    '';
}
