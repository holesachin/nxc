{ pkgs, ... }:

{
	environment.systemPackages = with pkgs; [
		# (unstable.llama-cpp.override { cudaSupport = true; })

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
		neovim
		nvtopPackages.full
		pciutils
		powertop
		tree-sitter
		unzip
		upower
		usbutils
		wget
		tree
		zip
		pkg-config
		sshfs
	];
}
