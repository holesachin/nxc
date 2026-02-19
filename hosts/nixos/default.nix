{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ./boot.nix
    ./desktop.nix
    ./packages.nix
  ];
}
