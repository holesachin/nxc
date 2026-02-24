{ config, pkgs, inputs, ... }:

let 
  nxc = "${config.home.homeDirectory}/nxc";
  dotfiles = "${nxc}/config";
  scripts = "${nxc}/bin";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
  configs = {
    alacritty = "alacritty";
    hypr = "hypr";
    kitty = "kitty";
    ghostty = "ghostty";
    mpv = "mpv";
    nbfc = "nbfc";
    nvim = "nvim";
    qutebrowser = "qutebrowser";
    rofi = "rofi";
    tmux = "tmux";
    waybar = "waybar";
    swayimg = "swayimg";
  };
in
{
  imports = [
    ./packages.nix
    ./shell.nix
  ];

  home.username = "sachin";
  home.homeDirectory = "/home/sachin";
  home.stateVersion = "25.11";
  programs.home-manager.enable = true;

  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 10;
  };

  gtk = {
    enable = true;
    theme.package = pkgs.dracula-theme;
    theme.name = "Dracula";
    iconTheme.package = pkgs.papirus-icon-theme;
    iconTheme.name = "Papirus-Dark";
    font.name = "ShureTechMono Nerd Font Mono";
    font.size = 11;
  };

  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style = {
      package = pkgs.rose-pine-kvantum;
      name = "kvantum";
    };
  };

  # links configs to ~/.config
  xdg.configFile = builtins.mapAttrs (name: subpath: {
    source = create_symlink "${dotfiles}/${subpath}";
    recursive = true;
  }) configs;

  home.file = {
    ".zshrc".source = create_symlink "${dotfiles}/zsh/zshrc";
    ".xinitrc".source = create_symlink "${dotfiles}/xorg/xinitrc";
    ".config/user-dirs.dirs".source = create_symlink "${dotfiles}/xdg/user-dirs.dirs";
    ".local/xbin".source = create_symlink "${scripts}";
  };

  # Session variables
  home.sessionVariables = {
    EDITOR = "nvim";
    BROWSER = "zen-beta";
  };
}
  # Add secrets from .secrets.env for GUI apps
  home.sessionVariables = {
    EDITOR = "nvim";
    BROWSER = "zen-beta";
    # Add any secrets needed by GUI applications here
  };

