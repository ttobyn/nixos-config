{ config, lib, pkgs, ... }:

let
  cfg = config.services.cs2-picker;

  cli = pkgs.writeShellScriptBin "cs2-picker" ''
    exec ${pkgs.python3}/bin/python3 -I ${./cs2-picker.py} --nft ${pkgs.nftables}/bin/nft "$@"
  '';

  apply = "${cli}/bin/cs2-picker apply --allow ${lib.escapeShellArg (lib.concatStringsSep "," cfg.regions)}";

  hardening = {
    DynamicUser = true;
    AmbientCapabilities = [ "CAP_NET_ADMIN" ];
    CapabilityBoundingSet = [ "CAP_NET_ADMIN" ];
    NoNewPrivileges = true;
    ProtectSystem = "strict";
    ProtectHome = true;
    PrivateTmp = true;
    PrivateDevices = true;
    ProtectKernelModules = true;
    ProtectControlGroups = true;
    RestrictAddressFamilies = [ "AF_INET" "AF_INET6" "AF_NETLINK" "AF_UNIX" ];
    RestrictNamespaces = true;
    LockPersonality = true;
  };
in
{
  options.services.cs2-picker = {
    enable = lib.mkEnableOption "CS2 matchmaking server picker (nftables relay blocklist)";

    regions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "fra" "ams" ];
      description = "Relay region keys to keep reachable. Every other region is blocked. Run `cs2-picker list` for valid keys.";
    };

    refreshInterval = lib.mkOption {
      type = lib.types.str;
      default = "daily";
      description = "systemd OnCalendar expression for re-fetching relay addresses.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.regions != [ ];
        message = "services.cs2-picker.regions must not be empty";
      }
    ];

    environment.systemPackages = [ cli ];

    systemd.services.cs2-picker = {
      description = "CS2 relay blocklist";
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = hardening // {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = apply;
        ExecStop = "${cli}/bin/cs2-picker remove";
        Restart = "on-failure";
        RestartSec = "30s";
      };
    };

    systemd.services.cs2-picker-refresh = {
      description = "Refresh CS2 relay blocklist";
      requisite = [ "cs2-picker.service" ];
      after = [ "cs2-picker.service" "network-online.target" ];
      serviceConfig = hardening // {
        Type = "oneshot";
        ExecStart = apply;
      };
    };

    systemd.timers.cs2-picker-refresh = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = cfg.refreshInterval;
        Persistent = true;
        RandomizedDelaySec = "1h";
      };
    };
  };
}
