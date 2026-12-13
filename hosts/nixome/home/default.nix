{ config, pkgs, inputs, ... }:

let 
	home = "${config.home.homeDirectory}";
	nxc = "${home}/nxc";
	dotfiles = "${nxc}/hosts/nixome/config";
	scripts = "${nxc}/bin";
	create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
	configs = {
		helix = "helix";
		jjui = "jjui";
		nvim = "nvim";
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

	# links configs to ~/.config
	xdg.configFile = builtins.mapAttrs (name: subpath: {
		source = create_symlink "${dotfiles}/${subpath}";
		recursive = true;
	}) configs;

	home.file = {
		".zshrc".source = create_symlink "${dotfiles}/zsh/zshrc";
		".config/user-dirs.dirs".source = create_symlink "${dotfiles}/xdg/user-dirs.dirs";
		".local/xbin".source = create_symlink "${scripts}";
	};

	# Session variables
	home.sessionVariables = {
		EDITOR = "nvim";
	};
}

