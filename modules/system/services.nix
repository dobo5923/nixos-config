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

  # Питание
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="c821", TEST=="power/control", ATTR{power/control}="on"
    '';
}
