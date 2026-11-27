{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system/base.nix
    ../../modules/system/nvidia.nix
    ../../modules/system/compositors.nix
    ../../modules/system/gaming.nix
    ../../modules/system/media.nix
    ../../modules/system/apps.nix
    ../../modules/system/vpn.nix
    ../../Scripts/cs2-picker.nix
  ];

  services.cs2-picker = {
    enable = true;
    regions = [ "lhr" "dlhr" "par" "ams" "fra" "dfra" ];
  };
  
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-lts;
}
