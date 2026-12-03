{ pkgs, ... }:

{
	imports = [
		./hardware.nix
			./packages.nix
	];

	## BOOT CONFIGURATION
	boot.loader = {
		systemd-boot.enable = true;
		efi.canTouchEfiVariables = true;
	};

	## NIX CONFIGURATION
	nix = {
		optimise.automatic = true;
		gc = {
			automatic = true;
			dates = "weekly";
			options = "--delete-older-than 30d";
		};
		settings = {
			experimental-features = [ "nix-command" "flakes" ];
			auto-optimise-store = true;
			max-free = 20 * 1024 * 1024 * 1024;
			min-free = 10 * 1024 * 1024 * 1024;
			substituters = [
				"https://cache.nixos.org"
					"https://nix-community.cachix.org"
			];
			trusted-public-keys = [
				"cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
					"nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
			];
		};
	};

	nixpkgs.config.allowUnfree = true;

	## SYSTEM VERSION
	system.stateVersion = "25.11";
}
