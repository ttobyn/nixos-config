{ pkgs, ... }:

let
  myPkgs = import ../../packages.nix { inherit pkgs; };
  jaySession = pkgs.writeTextFile {
    name = "jay-wayland-session";
    destination = "/share/wayland-sessions/jay.desktop";
    text = ''
      [Desktop Entry]
      Name=Jay
      Comment=Jay Wayland Compositor
      Exec=jay run
      Type=Application
    '';
    passthru.providedSessions = [ "jay" ];
  };
in
{
  services.displayManager.ly.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = myPkgs.portals;
    config.common.default = "*";
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  #Jay
  environment.systemPackages = myPkgs.compositors;
  services.displayManager.sessionPackages = [ jaySession ];
}
