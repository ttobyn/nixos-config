{ pkgs, ... }:

let
  myPkgs = import ./packages.nix { inherit pkgs; };
  papirus-white = pkgs.papirus-icon-theme.override { color = "white"; };
  gtkCss = ''
    @define-color window_bg_color #000000;
    @define-color window_fg_color #ffffff;
    @define-color view_bg_color #000000;
    @define-color view_fg_color #ffffff;
    @define-color headerbar_bg_color #000000;
    @define-color headerbar_fg_color #ffffff;
    @define-color headerbar_backdrop_color #000000;
    @define-color sidebar_bg_color #000000;
    @define-color sidebar_fg_color #ffffff;
    @define-color sidebar_backdrop_color #000000;
    @define-color dialog_bg_color #000000;
    @define-color dialog_fg_color #ffffff;
    @define-color popover_bg_color #000000;
    @define-color popover_fg_color #ffffff;
    @define-color card_bg_color #000000;
    @define-color card_fg_color #ffffff;
    @define-color tooltip_bg_color #000000;
    @define-color tooltip_fg_color #ffffff;
    @define-color content_view_bg #000000;
    @define-color thumbnail_bg_color #000000;
    @define-color theme_bg_color #000000;
    @define-color theme_base_color #000000;
    @define-color theme_fg_color #ffffff;
    @define-color theme_text_color #ffffff;
    @define-color theme_unfocused_bg_color #000000;
    @define-color theme_unfocused_base_color #000000;
    @define-color theme_unfocused_fg_color #ffffff;
    @define-color theme_unfocused_text_color #ffffff;
    @define-color borders #111111;
    @define-color theme_borders #111111;
    @define-color unfocused_borders #111111;
    @define-color shade_color rgba(0,0,0,0);
    @define-color theme_selected_bg_color #ffffff;
    @define-color theme_selected_fg_color #000000;
    @define-color theme_unfocused_selected_bg_color #ffffff;
    @define-color theme_unfocused_selected_fg_color #000000;
    @define-color accent_color #ffffff;
    @define-color accent_bg_color #ffffff;
    @define-color accent_fg_color #000000;
    selection {
      background-color: #ffffff;
      color: #000000;
    }
    .view:selected,
    .view row:selected,
    treeview.view:selected,
    treeview.view row:selected {
      background-color: #ffffff;
      color: #000000;
    }
  '';
in
{
  imports = [
    ./modules/user/spotify.nix
  ];

  home.pointerCursor = {    enable = true;
    gtk.enable = true;

    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
};

  home.username = "tobyn";
  home.homeDirectory = "/home/tobyn";
  home.stateVersion = "26.05";

  programs.git.enable = true;

  programs.obs-studio = {
    enable = true;
    package = pkgs.obs-studio.override {
      cudaSupport = true;
    };
    plugins = [ pkgs.obs-studio-plugins.obs-pipewire-audio-capture ];
  };

  programs.zsh = {
    enable = true;
    enableCompletion = false;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#nixos --show-trace -L";
      update = "cd /etc/nixos && sudo nix flake update && sudo nixos-rebuild switch --flake /etc/nixos#nixos --show-trace -L";
      rbt = "systemctl soft-reboot";
      vpn-uk = "sudo systemctl start wg-quick-surfshark-uk";
      vpn-nl = "sudo systemctl start wg-quick-surfshark-nl";
      vpn-us = "sudo systemctl start wg-quick-surfshark-us";
      vpn-off = "sudo systemctl stop wg-quick-surfshark-uk wg-quick-surfshark-nl wg-quick-surfshark-us";
      ssh-pi = "TERM=xterm-256color ssh root@192.168.1.29";
      serverselect = "nix-shell -p python3 nftables --run /home/tobyn/Scripts/serversel/serversel.py";
    };
    initContent = ''
      autoload -U compinit && compinit -C -d ~/.zcompdump

      fastfetch

      eval "$(starship init zsh)"

      commit() {
        git add -A
        git commit -m "''${*:-update}"
        git push
      }
    '';
  };

  home.packages = myPkgs.home;
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = papirus-white;
    };
    gtk3.extraCss = gtkCss;
    gtk4.extraCss = gtkCss;
  };
  home.file.".config/rofi".source = ./dotfiles/rofi;
  home.file.".config/jay".source = ./dotfiles/jay;
  home.file.".config/foot".source = ./dotfiles/foot;
  home.file.".config/waywall".source = ./dotfiles/waywall;
  home.file.".config/fastfetch".source = ./dotfiles/fastfetch;
  home.file.".config/starship.toml".source = ./dotfiles/starship/config.toml;
  home.file.".local/share/fonts".source = ./dotfiles/fonts;
  home.file.".icons/Papirus-Dark".source =
    "${papirus-white}/share/icons/Papirus-Dark";
  home.file.".local/share/wallpapers".source = ./assets/wallpapers;
  home.file.".config/easyeffects".source = ./dotfiles/easyeffects;
  home.file.".config/swappy".source = ./dotfiles/swappy; 
  home.file.".config/i3status-rust".source = ./dotfiles/i3status-rust;

  # LibreWolf !bangs (~/bangs-librewolf): script + data + chrome.manifest
  # into the default profile. Bootstrap lives in packages.nix
  # (librewolfWithBangs). To update: rebuild in ~/bangs-librewolf, copy
  # dist/* here, commit, rebuild. NOTE: profile suffix is per-install —
  # a brand-new profile needs these paths adjusted (or ./install.sh).
  home.file.".config/librewolf/librewolf/z0c6tct9.default/chrome/JS/bangs.uc.js".source =
    ./pkgs/librewolf-bangs/bangs.uc.js;
  home.file.".config/librewolf/librewolf/z0c6tct9.default/chrome/bangs.json".source =
    ./pkgs/librewolf-bangs/bangs.json;
  home.file.".config/librewolf/librewolf/z0c6tct9.default/chrome/utils/chrome.manifest".text =
    "content userscripts ../JS/\n";
}
