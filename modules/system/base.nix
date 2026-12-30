{ pkgs, lib, ... }:
let
  myPkgs = import ../../packages.nix { inherit pkgs; };
in
{
  programs.zsh.enable = true;
  programs.appimage.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.supportedFilesystems = [ "ntfs" ];
  boot.kernelModules = [ "i2c-dev" ];

  networking.hostName = lib.mkDefault "nixos";
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
  
  # Cap journal growth so logs can't fill the disk.
  services.journald.settings.Journal = {
    SystemMaxUse = "50M";
    SystemMaxFiles = 5;
    RateLimitBurst = 500;
    RateLimitIntervalSec = "30s";
  };

  programs.dconf.enable = true;

  services.udisks2.enable = true;

  time.timeZone = "Europe/London";

  fileSystems."/mnt/ssd2" = {
    device = "/dev/disk/by-uuid/1c3d9905-eb07-4ff2-8c87-6be7934848be";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  fileSystems."/mnt/corsair_mp600" = {
    device = "/dev/disk/by-uuid/50906c8a-2070-4092-a2a8-6bba0e29ae7d";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  fileSystems."/mnt/main_storage" = {
    device = "/dev/disk/by-uuid/5664518C64516FAB";
    fsType = "ntfs3";
    options = [ "rw" "uid=1000" "gid=100" "nofail" "force" ];
  };

  security.wrappers.jay = {
    owner = "root";
    group = "root";
    capabilities = "cap_sys_nice+ep";
    source = "${pkgs.jay}/bin/jay";
  };

  users.users."tobyn" = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" "gamemode" ];
    shell = pkgs.zsh;
    packages = myPkgs.userTobyn;
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # CachyOS kernel binary cache (maintainer's Hydra builds): lets kernel
  # bumps download prebuilt instead of compiling locally (~35 min + disk).
  # Only helps once Hydra has built that exact version; the kernel input is
  # currently pinned to 6.18.68 in flake.nix. cache.nixos.org listed first
  # explicitly because setting substituters replaces the default list.
  nix.settings.substituters = [
    "https://cache.nixos.org"
    "https://cache.lantian.pub/lantian"
  ];
  nix.settings.trusted-public-keys = [
    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nix.optimise.automatic = true;

  systemd.services.nix-gc.serviceConfig = {
    Nice = 19;
    IOSchedulingClass = "idle";
  };
  systemd.services.nix-optimise.serviceConfig = {
    Nice = 19;
    IOSchedulingClass = "idle";
  };

  systemd.services.flatpak-update = {
    description = "Update Flatpak applications";
    serviceConfig = {
      Type = "oneshot";
      Nice = 19;
      IOSchedulingClass = "idle";
      ExecStart = "${pkgs.flatpak}/bin/flatpak update -y --noninteractive";
    };
  };

  systemd.timers.flatpak-update = {
    description = "Run Flatpak update weekly";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
    };
  };

  system.stateVersion = "26.05";
}
