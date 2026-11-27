{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system/base.nix
    ../../modules/system/compositors.nix
    ../../modules/system/media.nix
    ../../modules/system/apps.nix
    ../../modules/system/vpn.nix
  ];

  networking.hostName = "laptop";

  systemd.services.serverselect = {
    description = "Apply valve server select SDR relay blocks";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.python3}/bin/python3 /home/tobyn/Scripts/serversel/serversel.py --apply";
      Environment = [
        "SERVERSEL_HOME=/home/tobyn"
        "SERVERSEL_NFT=${pkgs.nftables}/bin/nft"
      ];
    };
  };

  home-manager.users.tobyn.home.file.".config/i3status-rust".source =
    lib.mkForce ../../dotfiles/i3status-rust-laptop;

  home-manager.users.tobyn.home.file.".config/jay".source =
    lib.mkForce ../../dotfiles/jay-laptop;
}
