{ config, pkgs, inputs, ... }:

let 
	dotfiles = "${config.home.homeDirectory}/dotfiles";
	create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
	configs = {
		alacritty = "alacritty";
		awesome = "awesome";
		hypr = "hypr";
		kitty = "kitty";
		foot = "foot";
		mako = "mako";
		mpd = "mpd";
		mpv = "mpv";
		nbfc = "nbfc";
		ncmpcpp = "ncmpcpp";
		nvim = "nvim";
		picom = "picom";
		qutebrowser = "qutebrowser";
		rofi = "rofi";
		bspwm = "bspwm";
		sxhkd = "sxhkd";
		polybar = "polybar";
		sxiv = "sxiv";
		lf = "lf";
		tmux = "tmux";
		waybar = "waybar";
	};
in

	{

	home.username = "sachin";
	home.homeDirectory = "/home/sachin";
	home.stateVersion = "25.05";
	programs.home-manager.enable = true;

	programs.bash = {
		enable = true;
		shellAliases = {
			vim = "nvim";
			nixup = "sudo nixos-rebuild switch --impure --flake ~/nxc#nixos";
			hmup = "home-manager switch --flake ~/nxc#sachin";
		};
	};

	programs.git = {
		enable = true;
		userName = "holesachin";
		userEmail = "holesachin007@gmail.com";
	};

	home.pointerCursor = {
		gtk.enable = true;
		x11.enable = true;
		package = pkgs.bibata-cursors;
		name = "Bibata-Modern-Ice";
		size = 10;
	};

	programs.obs-studio = {
		enable = true;
		package = ( pkgs.obs-studio.override {
			cudaSupport = true;
		});
		plugins = with pkgs.obs-studio-plugins; [
			wlrobs
			obs-backgroundremoval
			obs-pipewire-audio-capture
			obs-vaapi
			obs-gstreamer
			obs-vkcapture
			waveform
			droidcam-obs
		];
	};

	programs.distrobox.enable = true;
	# programs.distrobox.containers = {
	# 	ubuntu = {
	# 		entry = true;
	# 		image = "ubuntu:latest";
	# 	};
	# };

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
	xdg.configFile = builtins.mapAttrs ( name: subpath: {
		source = create_symlink "${dotfiles}/${subpath}";
		recursive = true;
	}) configs;

	home.file = {
		".zshrc".source = create_symlink "${dotfiles}/zsh/zshrc";
		".xinitrc".source = create_symlink "${dotfiles}/xorg/xinitrc";
		".config/user-dirs.dirs".source = create_symlink "${dotfiles}/xdg/user-dirs.dirs";
		".local/scripts".source = create_symlink "${dotfiles}/scripts";
	};

	services.ollama = {
		enable = true;
		host = "[::]";
		acceleration = "cuda";
	};

	# install packages
	home.packages = with pkgs; [
		acpi
		alacritty
		android-studio
		arduino-cli
		arduino-ide
		aria2
		audacity
		bat
		bitwarden-cli
		brave
		brightnessctl
		bun
		cliphist
		cobra-cli
		dash
		fastfetch
		feh
		firefox
		gh
		ghostty
		gimp3
		glow 
		go
		gparted
		gum
		hyprpicker
		hyprshot
		imagemagick
		inputs.zen-browser.packages.${pkgs.system}.default
		kitty
		lazydocker
		lazygit
		lf
		libsForQt5.qt5ct
		libsForQt5.qtstyleplugin-kvantum
		lua
		lua53Packages.luarocks
		mako
		mate.caja
		minecraft-server
		mpc
		mpd
		mpv
		nats-top
		natscli
		ncmpcpp
		neovide
		networkmanagerapplet
		nil
		nixpkgs-fmt
		nodejs
		nvtopPackages.full
		nwg-displays
		nwg-look
		obsidian
		pcmanfm
		pnpm
		polybar
		pulsemixer
		python314
		qutebrowser
		rclone
		ripgrep
		rofi
		scrcpy
		sqlc
		swaybg
		sxhkd
		sxiv
		thonny
		tmate
		tmux
		todoist
		trash-cli
		uv
		vscode
		wails
		waybar
		wl-clipboard
		wlr-randr
		xorg.xrandr
		xwayland-satellite
		yarn
		yt-dlp
		ytfzf
		zed-editor
	];

}
