{ config, pkgs, lib, ... }:

{
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;
    settings = {
      capture = "wlr";
      output_name = "MOONLIGHT";
    };
  };

  services.avahi = {
    enable = true;
    openFirewall = true;
    publish = {
      enable = true;
      userServices = true;
    };
  };

  networking.firewall = {
    enable = true;

    allowedTCPPorts = [
      47984
      47989
      47990
      48010
    ];

    allowedUDPPorts = [
      5353
      47998
      47999
      48000
    ];
  };
}