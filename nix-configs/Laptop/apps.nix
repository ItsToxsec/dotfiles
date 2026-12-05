{ inputs, config, pkgs, ... }:
let unstable = import <unstable>
  { config = {allowUnfree = true; }; };
in
{
  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
environment.systemPackages = with pkgs; [
  ];
}
