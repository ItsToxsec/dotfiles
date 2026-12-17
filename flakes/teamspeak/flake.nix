{
  description = "Standalone TeamSpeak 6 client";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      version = "6.0.0-beta5.3";

      teamspeak = pkgs.teamspeak6-client.overrideAttrs (old: {
        inherit version;

        src = pkgs.fetchurl {
          name = "teamspeak-client.tar.xz";

          url = "https://files.teamspeak-services.com/pre_releases/client/${version}/teamspeak-client.tar.xz";

          hash = "sha256-huSjPe8suSKbhvvaNLsRKYVfu76YcM6oIUGZFL83jTU=";
        };
      });

    in
    {
      packages.${system} = {
        default = teamspeak;
        teamspeak6-client = teamspeak;
      };
    };
}