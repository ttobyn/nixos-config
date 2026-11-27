{ pkgs, ... }:
let
  myPkgs = import ../../packages.nix { inherit pkgs; };
in
{
 #native
  powerManagement.cpuFreqGovernor = "performance";
  hardware.graphics.enable32Bit = true;
  hardware.steam-hardware.enable = true;
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
    protontricks.enable = true;
    extraCompatPackages = myPkgs.steamCompat;
  };
  boot.kernelModules = [ "ntsync" ];
  boot.kernelParams = [
    "nowatchdog"
    "nmi_watchdog=0"
    "amd_pstate=active"
  ];
  systemd.services.cpu-boost = {
    description = "Enable CPU boost";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-tmpfiles-setup.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.bash}/bin/bash -c 'echo 1 > /sys/devices/system/cpu/cpufreq/boost'";
    };
  };
  programs.gamemode.enable = true;
  programs.gamemode.settings = {
    general = {
      renice = 10;
      inhibit_screensaver = 1;
      disable_splitlock = 1;
      softrealtime = "on";
      reaper_freq = 5;
      defaultgov = "performance";
      desiredgov = "performance";
    };
  };
  programs.gamescope.enable = true;
  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };
  environment.etc."libinput/local-overrides.quirks".text = ''
    [Never Debounce]
    MatchUdevType=mouse
    ModelBouncingKeys=1
  '';
  environment.sessionVariables.PROTON_ENABLE_NVAPI = "1";
  environment.systemPackages = myPkgs.gaming;
  boot.kernel.sysctl."vm.swappiness" = 1;
  boot.kernel.sysctl."vm.max_map_count" = 1048576;

}
