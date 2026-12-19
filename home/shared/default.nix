{ config, ... }:

let
	repo = "${config.home.homeDirectory}/nxc";
	shared = "${repo}/home/shared";
	create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
	sharedConfigs = [ 
		"nvim" 
		"tmux" 
	];
	sharedScripts = if builtins.pathExists ./bin then
		builtins.attrNames (builtins.readDir ./bin)
	else
		[ ];
in
{
	imports = [ ./packages.nix ];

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

	programs.git = {
		enable = true;
		settings.user.name = "holesachin";
		settings.user.email = "holesachin007@gmail.com";
		settings.extraConfig = {
			init.defaultBranch = "main";
			push.autoSetupRemote = true;
		};
	};
}
