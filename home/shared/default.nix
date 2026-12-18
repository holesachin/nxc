{ config, ... }:

let
	repo = "${config.home.homeDirectory}/nxc";
	shared = "${repo}/home/shared";
	create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
	sharedConfigs = [ "helix" "jjui" "mpv" "nvim" "tmux" ];
	sharedScripts = builtins.filter (name: name != ".keep") (builtins.attrNames (builtins.readDir ./bin));
in
{
	imports = [ ./packages.nix ./shell.nix ];

	home.username = "sachin";
	home.homeDirectory = "/home/sachin";
	home.stateVersion = "26.11";
	programs.home-manager.enable = true;

	xdg.configFile = builtins.listToAttrs (map (name: {
		inherit name;
		value = {
			source = create_symlink "${shared}/config/${name}";
			recursive = true;
		};
	}) sharedConfigs);

	home.file = builtins.listToAttrs (map (name: {
		name = ".local/xbin/${name}";
		value.source = create_symlink "${shared}/bin/${name}";
	}) sharedScripts) // {
		".zshrc".source = create_symlink "${shared}/config/zsh/zshrc";
	};

	home.sessionVariables = {
		EDITOR = "nvim";
		DBX_CONTAINER_MANAGER = "podman";
	};
}
