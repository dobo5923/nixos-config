{ lib, pkgs, ... }:

# VM-only test configuration for the rice. It is nested in vmVariant, so it
# does not touch the normal (live) system build. Run with:
#   nixos-rebuild build-vm --flake ~/nixos-config#nixos
#   ./result/bin/run-nixos-vm
# Or directly:
#   nix build ~/nixos-config#nixosConfigurations.nixos.config.system.build.vm
#   ./result/bin/run-nixos-vm
# Auto-login as dobo, 1920x1080, 6 GB RAM, 4 vCPU, SSH on localhost:2222.
{
  virtualisation.vmVariant = {
    virtualisation.memorySize = 4096;
    virtualisation.cores = 4;
    virtualisation.diskSize = 24576;
    virtualisation.resolution = { x = 1920; y = 1080; };

    virtualisation.qemu.options = [
      "-vga" "none"
      "-device" "virtio-vga-gl,xres=1920,yres=1080"
      "-display" "gtk,gl=on"
      "-full-screen"
      "-monitor" "unix:/tmp/opencode/rice-vm-monitor.sock,server=on,wait=off"
      "-serial" "file:/tmp/opencode/rice-vm-serial.log"
    ];

    virtualisation.forwardPorts = [
      { from = "host"; host.port = 2222; guest.port = 22; }
    ];

    services.displayManager.autoLogin = {
      enable = true;
      user = "dobo";
    };

    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };
    users.users.dobo.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFesp6g7vryo1B8RQI6gTip0/1EkVDy6qLY+pljjHqhR rice-vm"
    ];

    # Convenience for experimenting inside the test VM only.
    security.sudo.wheelNeedsPassword = false;

    # Host-only services that are noisy or unnecessary in the test VM.
    services.monado.enable = lib.mkForce false;
    services.zapret-rust.enable = lib.mkForce false;
    programs.throne.enable = lib.mkForce false;
    services.printing.enable = lib.mkForce false;
    services.blueman.enable = lib.mkForce false;
    hardware.bluetooth.enable = lib.mkForce false;
    services.avahi.enable = lib.mkForce false;
  };
}
