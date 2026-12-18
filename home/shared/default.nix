{ config, ... }:

let
	repo = "${config.home.homeDirectory}/nxc";
	shared = "${repo}/home/shared";
	create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
	shellFunctions = "${shared}/shell/functions.sh";
	sharedConfigs = [ "helix" "jjui" "mpv" "nvim" "tmux" ];
	sharedScripts = if builtins.pathExists ./bin then
		builtins.attrNames (builtins.readDir ./bin)
	else
		[ ];
in
{
	imports = [ ./packages.nix ];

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
		".config/nxc/shell/functions.sh".source = create_symlink shellFunctions;
	};

	home.sessionVariables = {
		EDITOR = "nvim";
		DBX_CONTAINER_MANAGER = "podman";
	};

	programs.bash = {
		enable = true;
		initExtra = ''
			. "${config.xdg.configHome}/nxc/shell/functions.sh"
		'';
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
