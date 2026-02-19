{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    (llama-cpp.override { cudaSupport = true; })

    cmake
    cmd-polkit
    cudatoolkit
    curl
    dconf
    distrobox
    ffmpeg-full
    fzf
    gcc
    git
    gnumake
    home-manager
    htop
    inotify-info
    inotify-tools
    jq
    libsForQt5.qt5.qtgraphicaleffects
    libsForQt5.qt5.qtquickcontrols
    lsof
    minimal-grub-theme
    nbfc-linux 
    ncdu
    neovim
    nvtopPackages.full
    pass
    pciutils
    tree-sitter
    unzip
    usbutils
    wget
    whisper-cpp
    zip
  ];
}
