{ config, pkgs, inputs, ... }:

let 
	home = "${config.home.homeDirectory}";
	nxc = "${home}/nxc";
	dotfiles = "${nxc}/home/config";
	scripts = "${nxc}/bin";
	create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
	configs = {
		alacritty = "alacritty";
		ghostty = "ghostty";
		helix = "helix";
		hypr = "hypr";
		jjui = "jjui";
		kitty = "kitty";
		mango = "mango";
		mpv = "mpv";
		nbfc = "nbfc";
		nvim = "nvim";
		rofi = "rofi";
		swayimg = "swayimg";
		tmux = "tmux";
	};
in
	{
	imports = [
		./packages.nix
		./shell.nix
	];

	home.username = "sachin";
	home.homeDirectory = "/home/sachin";
	home.stateVersion = "26.11";
	programs.home-manager.enable = true;

	home.pointerCursor = {
		enable = true;
		gtk.enable = true;
		x11.enable = true;
		package = pkgs.bibata-cursors;
		name = "Bibata-Modern-Ice";
		size = 10;
	};

	gtk = {
		enable = true;
		theme.package = pkgs.materia-theme;
		theme.name = "Materia-dark";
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
		".config/systemd/user/voxtype.service.d/gpu.conf".text = ''
			[Service]
			Environment=VOXTYPE_VULKAN_DEVICE=nvidia
		'';
		".local/xbin".source = create_symlink "${scripts}";
	};

	# Session variables
	home.sessionVariables = {
		EDITOR = "nvim";
		BROWSER = "zen";
		DBX_CONTAINER_MANAGER = "podman";
	};
}

