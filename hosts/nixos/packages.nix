{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    (llama-cpp.override { cudaSupport = true; })

    cmake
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
    unstable.neovim
    nvtopPackages.full
    pciutils
    tree-sitter
    unzip
    usbutils
    wget
    whisper-cpp
		tree
    zip
  ];
}
