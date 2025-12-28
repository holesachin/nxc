{ config, pkgs, inputs, ... }:

let 
	dotfiles = "${config.home.homeDirectory}/dotfiles";
	create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
	configs = {
		alacritty = "alacritty";
		hypr = "hypr";
		kitty = "kitty";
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
	home.username = "sachin";
	home.homeDirectory = "/home/sachin";
	home.stateVersion = "25.11";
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
		settings.user.name = "holesachin";
		settings.user.email = "holesachin007@gmail.com";
		settings.extraConfig = {
			init.defaultBranch = "main";
			push.autoSetupRemote = true;
		};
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
		package = (pkgs.obs-studio.override {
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
		".local/scripts".source = create_symlink "${dotfiles}/scripts";
	};

	# services.ollama = {
	# 	enable = true;
	# 	host = "[::]";
	# 	acceleration = "cuda";
	# };

	# install packages
	home.packages = with pkgs; [
		# System utilities
		acpi
		android-tools
		aria2
		brightnessctl
		cpufetch
		fastfetch
		imagemagick
		scrcpy
		
		# Terminals
		alacritty
		kitty
		unstable.ghostty
		
		# File managers
		lf
		mate.caja
		pcmanfm
		
		# Media
		mpv
		swayimg
		sxiv
		wf-recorder
		yt-dlp
		ytfzf
		
		# Music
		mpc
		mpd
		ncmpcpp
		
		# Wayland tools
		cliphist
		hyprpicker
		hyprshot
		networkmanagerapplet
		nwg-displays
		nwg-look
		slurp
		swaybg
		waybar
		wl-clipboard
		wlr-randr
		rofi
		
		# Development
		bat
		cobra-cli
		dash
		gh
		go
		goose
		gum
		lazydocker
		lazygit
		lua
		lua53Packages.luarocks
		nats-server
		nats-top
		natscli
		nsc
		nil
		nixpkgs-fmt
		nodejs
		nvtopPackages.full
		pnpm
		pulsemixer
		python314
		ripgrep
		sql-migrate
		sqlc
		tg
		thonny
		tmux
		tmate
		trash-cli
		uv
		wails
		yarn
		
		# Browsers & Apps
		gimp3
		inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
		libsForQt5.qt5ct
		libsForQt5.qtstyleplugin-kvantum
		obsidian
		qutebrowser
		rclone
		vscode
	];

	# Session variables
	home.sessionVariables = {
		EDITOR = "nvim";
	};
}
