{ config, pkgs, ... }:

let
	repo = "${config.home.homeDirectory}/nxc";
	host = "${repo}/home/hxome";
	create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
	hostConfigs = [ 
		"alacritty" 
		"xdg" 
	];
	hostScripts = builtins.attrNames (builtins.readDir ./bin);
in
{
	imports = [ ./packages.nix ../shared/default.nix ];

	home.username = "sachin";
	home.homeDirectory = "/home/sachin";
	home.stateVersion = "26.11";
	programs.home-manager.enable = true;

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

}
