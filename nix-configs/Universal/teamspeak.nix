{ pkgs, lib, ... }:

let
  version = "6.0.0-beta5.3";

  teamspeak6 = pkgs.teamspeak6-client.overrideAttrs (old: {
    inherit version;

    src = pkgs.fetchurl {
      url = "https://files.teamspeak-services.com/pre_releases/client/${version}/teamspeak-client.tar.xz";
      hash = lib.fakeHash;
    };
  });

in
{
  environment.systemPackages = [
    teamspeak6
  ];
}