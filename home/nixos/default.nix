{ config, pkgs, ... }:

let
	repo = "${config.home.homeDirectory}/nxc";
	host = "${repo}/home/nixos";
	create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
	hostConfigs = [ 
		"alacritty" 
		"hypr" 
		"kitty" 
		"lf" 
		"nbfc" 
		"rofi" 
		"swayimg" 
		"xdg" 
		"xorg" 
	];
	hostScripts = builtins.attrNames (builtins.readDir ./bin);
in
{
	imports = [ ./packages.nix ../shared/default.nix ];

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
		style.package = pkgs.rose-pine-kvantum;
		style.name = "kvantum";
	};

	xdg.configFile = builtins.listToAttrs (map (name: {
		inherit name;
		value = {
			source = create_symlink "${host}/config/${name}";
			recursive = true;
		};
	}) hostConfigs);

	home.file = builtins.listToAttrs ([
		{
			name = ".xinitrc";
			value.source = create_symlink "${host}/config/xorg/xinitrc";
		}
		{
			name = ".config/user-dirs.dirs";
			value.source = create_symlink "${host}/config/xdg/user-dirs.dirs";
		}
	] ++ map (name: {
		name = ".local/xbin/${name}";
		value.source = create_symlink "${host}/bin/${name}";
	}) hostScripts);

	home.sessionVariables.BROWSER = "zen";
}
