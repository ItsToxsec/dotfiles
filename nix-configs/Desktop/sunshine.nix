{ config, pkgs, lib, ... }:

{
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;

    settings = {
      sunshine_name = "nixosPC";

      capture = "wlr";
      encoder = "vaapi";
      output_name = "";

      global_prep_cmd = builtins.toJSON [
        {
          do = "${pkgs.bash}/bin/bash /home/itstoxsec/dotfiles/Scripts/sunshine-start.sh";
          undo = "${pkgs.bash}/bin/bash /home/itstoxsec/dotfiles/Scripts/sunshine-stop.sh";
          elevated = false;
        }
      ];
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

  environment.systemPackages = with pkgs; [
    jq
  ];
}