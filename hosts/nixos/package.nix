{ pkgs, ... }:

{
	environment.systemPackages = with pkgs; [
		brightnessctl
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
		qt5.qtgraphicaleffects
		qt5.qtquickcontrols
		lsof
		nbfc-linux
		ncdu
		unstable.neovim
		nvtopPackages.full
		pciutils
		powertop
		# tree-sitter
		unzip
		upower
		usbutils
		wget
		tree
		zip
		pkg-config
		sshfs
		acpica-tools
	];
}
