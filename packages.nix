{ pkgs }:
let
  ninbot = pkgs.callPackage ./pkgs/ninbot.nix { };
  eggmouse = pkgs.callPackage ./pkgs/eggmouse.nix { };
  osu-collect = pkgs.callPackage ./pkgs/osu-collect.nix { };

  # !bangs for LibreWolf (~/bangs-librewolf): appends a bootstrap to
  # mozilla.cfg that loads <profile>/chrome/JS/bangs.uc.js into every
  # browser window, and disables the autoconfig sandbox so the bootstrap
  # can use Cc/Ci/ChromeUtils (fx-autoconfig technique). Profile scripts
  # come from ~/bangs-librewolf/install.sh — keep bootstrap.js in sync
  # with the text below.
  librewolfBangsBootstrap = ''
    // ---- bangs-librewolf bootstrap (appended to mozilla.cfg) ----
    try {
      const dirSvc = Cc["@mozilla.org/file/directory_service;1"].getService(Ci.nsIProperties);
      const manifestFile = dirSvc.get("UChrm", Ci.nsIFile);
      manifestFile.append("utils");
      manifestFile.append("chrome.manifest");
      if (manifestFile.exists()) {
        Components.manager.QueryInterface(Ci.nsIComponentRegistrar).autoRegister(manifestFile);
      }
    } catch (e) {}
    try {
      const bangsBootstrapObserver = {
        observe(subject) {
          try {
            const win = subject;
            if (!win || !win.document || !win.setTimeout) return;
            let attempts = 0;
            const tryLoad = function () {
              attempts++;
              try {
                const isBrowser = win.document.documentElement &&
                  win.document.documentElement.getAttribute("windowtype") === "navigator:browser";
                if (!isBrowser) {
                  if (attempts < 100) win.setTimeout(tryLoad, 100);
                  return;
                }
                if (win.__bangsLibreWolfLoaded) return;
                win.__bangsLibreWolfLoaded = true;
                Services.scriptloader.loadSubScriptWithOptions(
                  "chrome://userscripts/content/bangs.uc.js",
                  { target: win, ignoreCache: true });
              } catch (e) {
                try { Services.prefs.setStringPref("bangs.librewolf.loaderror", String(e)); } catch (_) {}
              }
            };
            tryLoad();
          } catch (e) {}
        },
        QueryInterface: ChromeUtils.generateQI(["nsIObserver"]),
      };
      Cc["@mozilla.org/observer-service;1"].getService(Ci.nsIObserverService)
        .addObserver(bangsBootstrapObserver, "domwindowopened", false);
    } catch (e) {}
    // ---- end bangs-librewolf bootstrap ----
  '';
  librewolfWithBangs = pkgs.librewolf.overrideAttrs (old: {
    buildCommand = old.buildCommand + ''
      cat ${pkgs.writeText "librewolf-bangs-bootstrap.js" librewolfBangsBootstrap} >> $out/lib/librewolf/mozilla.cfg
      printf '%s\n' 'pref("general.config.sandbox_enabled", false);' >> $out/lib/librewolf/defaults/pref/autoconfig.js
    '';
  });
in
with pkgs; {
  ##apps
  apps = [
    foot
    fastfetch
    bluetui
    btop
    opencode
    vim
    gedit
    wget
    git
    ffmpegthumbnailer
    usbutils
    libimobiledevice
    ifuse
    glib
    p7zip
    file-roller
    unzip
    zip
    cliphist
    wl-clipboard
    i3status-rust
    swaybg
    adwaita-icon-theme
    mpv
    grim
    slurp
    swappy
    ntfs3g
    strace
    qbittorrent
    nicotine-plus
    ninbot
    eggmouse
    osu-collect
    librewolfWithBangs
    firefox
  ];

  ##gaming
  gaming = [
    (prismlauncher.override { jdks = [ jdk17 ]; })
    waywall
    vulkan-tools
    winetricks
    glfw3-minecraft
    heroic
    bedrock-on-linux
    mangohud
    osu-lazer-bin
  ];

  ##gaming-steam-compat
  steamCompat = [
    proton-ge-bin
    proton-cachyos-v3
  ];

  ##media
  media = [
    easyeffects
    qpwgraph
    playerctl
  ];

  ##networking
  networking = [
    wireshark
    nmap
    aircrack-ng
    hashcat
    airgeddon
  ];

  ##compositors
  compositors = [
    jay
    xwayland
  ];

  ##portals
  portals = [
    xdg-desktop-portal-gtk
  ];

  ##home
  home = [
    rofi
    starship
  ];

  ##gtk
  gtkPkgs = [
    adw-gtk3
  ];

  ##base
  userTobyn = [
    tree
  ];

  ##fonts
  fonts = [
    nerd-fonts.jetbrains-mono
  ];

  ##thunar
  thunarPlugins = [
    thunar-volman
    thunar-archive-plugin
    thunar-media-tags-plugin
  ];
}
