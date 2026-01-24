{ config, pkgs, inputs, ... }:

let 
	nxc = "${config.home.homeDirectory}/nxc";
	dotfiles = "${nxc}/config";
	scripts = "${nxc}/scripts";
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
		".local/scripts".source = create_symlink "${scripts}";
	};

	# services.ollama = {
	# 	enable = true;
	# 	host = "[::]";
	# 	acceleration = "cuda";
	# };

	# install packages
	home.packages = with pkgs; [
		acpi
		alacritty
		android-studio
		android-tools
		antigravity
		aria2
		bat
		biome
		brave
		brightnessctl
		bun
		chromium
		cliphist
		cobra-cli
		dash
		discordo
		fastfetch
		gh
		go
		goose
		gum
		glow
		hyprpicker
		hyprshot
		imagemagick
		inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
		jj-fzf
		jjui
		jujutsu
		kitty
		lazygit
		lazyjj
		lf
		libsForQt5.qt5ct
		libsForQt5.qtstyleplugin-kvantum
		lua
		lua53Packages.luarocks
		mate.caja
		mpc
		mpd
		mpv
		nats-server
		nats-top
		natscli
		ncmpcpp
		networkmanagerapplet
		nil
		nixpkgs-fmt
		nodejs
		nsc
		nvtopPackages.full
		nwg-displays
		nwg-look
		obsidian
		pcmanfm
		pgweb
		pnpm
		pulsemixer
		python314
		qutebrowser
		rclone
		ripgrep
		rofi
		scrcpy
		slurp
		sql-migrate
		sqlc
		swaybg
		swayimg
		sxiv
		tg
		tmate
		tmux
		trash-cli
		unstable.dms-shell
		unstable.ghostty
		unstable.opencode
		unstable.quickshell
		uv
		vesktop
		wails
		waybar
		wf-recorder
		wl-clipboard
		wlr-randr
		yarn
		zoxide
		zathura
		zathuraPkgs.zathura_pdf_poppler
	];

	# Session variables
	home.sessionVariables = {
		EDITOR = "nvim";
		BROWSER = "zen-beta";
	};
}
