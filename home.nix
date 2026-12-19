{ pkgs, ... }:

let
  myPkgs = import ./packages.nix { inherit pkgs; };
  papirus-white = pkgs.papirus-icon-theme.override { color = "white"; };
  gtkCss = builtins.readFile ./dotfiles/gtk/monochrome.css;
in
{
  imports = [
    ./modules/user/spotify.nix
  ];

  home.pointerCursor = {
    enable = true;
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
      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#$(hostname) --show-trace -L";
      update = "cd /etc/nixos && sudo nix flake update && sudo nixos-rebuild switch --flake /etc/nixos#$(hostname) --show-trace -L";
      buildall = "nix build --no-link /etc/nixos#nixosConfigurations.nixos.config.system.build.toplevel /etc/nixos#nixosConfigurations.laptop.config.system.build.toplevel";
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

  # Firefox !bangs: handled system-wide by
  # programs.gecko-search-shortcuts.enable in flake.nix (wrapped Firefox +
  # profile files auto-discovered at activation).
}
