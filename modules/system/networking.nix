{ ... }:

{
  networking.hostName = "nixos";

  networking.networkmanager.enable = true;

  networking.firewall.enable = true;
  networking.nftables.enable = true;

  services.avahi = {
    enable = true;
    nssmdns4 = true; # Позволяет системе разрешать .local адреса в IPv4
    openFirewall = true; # Открывает UDP-порт 5353 для mDNS
  };
}
