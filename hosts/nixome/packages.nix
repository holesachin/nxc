{ pkgs, ... }:

{

	environment.systemPackages = with pkgs; [
		neovim
		git
		# htop
		tmux
		wget
		waypipe
		alacritty
		rsync
		home-manager
	];

}
