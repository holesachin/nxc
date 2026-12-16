{ lib, pkgs, ... }:

{
	imports = [
		./hardware.nix
		./hp-charge-limit.nix
		./desktop.nix
		./multi-wan.nix
		./packages.nix
	];

	## BOOT CONFIGURATION
	boot = {
		kernelParams = [
			"amdgpu.gttsize=3072"
			"btusb.enable_autosuspend=n"
		];
		loader = {
			efi.canTouchEfiVariables = true;
			# ESP is mounted at /boot (see hardware-configuration.nix).
			efi.efiSysMountPoint = "/boot";
			timeout = 5;
			grub.enable = false;
			systemd-boot = {
				enable = true;
				configurationLimit = 10;
			};
		};
	};

	## NIX CONFIGURATION
	nix.optimise = {
		automatic = true;
		dates = [ "weekly" ];
	};
	nix.gc = {
		automatic = true;
		dates = "weekly";
		options = "--delete-older-than 30d";
	};
	nix.settings = {
		experimental-features = [ "nix-command" "flakes" ];
		auto-optimise-store = true;

		# Allow wheel users to deploy locally-built (unsigned) paths here
		trusted-users = [ "root" "@wheel" ];

		# Automatic cleanup when disk space is low
		max-free = 20 * 1024 * 1024 * 1024; # Keep 20 GiB free
		min-free = 10 * 1024 * 1024 * 1024; # Trigger cleanup at 10 GiB free

		substituters = [
			"https://cache.nixos.org"
			"https://nix-community.cachix.org"
		];
		trusted-public-keys = [
			"cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
			"nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
		];
	};

	nixpkgs.config.allowUnfree = true;

	environment.sessionVariables.LD_LIBRARY_PATH =
		lib.makeLibraryPath [
			pkgs.cudaPackages.cuda_cudart
			pkgs.cudaPackages.libcublas.lib
			pkgs.stdenv.cc.cc.lib
		] + ":/run/opengl-driver/lib";

	## SYSTEM VERSION
	system.stateVersion = "26.11";
}
