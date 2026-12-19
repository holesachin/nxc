{ config, lib, pkgs, ... }:

{
	imports =
		[ # Include the results of the hardware scan.
			/etc/nixos/hardware-configuration.nix
		];

	# Use the systemd-boot EFI boot loader.
	boot.loader.systemd-boot.enable = true;
	boot.loader.efi.canTouchEfiVariables = true;

	## NIX CONFIGURATION
	nix = {
		optimise = {
			automatic = true;
			dates = [ "weekly" ];
		};
		gc = {
			automatic = true;
			dates = "weekly";
			options = "--delete-older-than 30d";
		};
		settings = {
			experimental-features = [ "nix-command" "flakes" ];
			# Allow wheel users to deploy locally-built (unsigned) paths here
			trusted-users = [ "root" "@wheel" ];

			# Automatic cleanup when disk space is low
			max-free = 20 * 1024 * 1024 * 1024; # Keep 5GB free
			min-free = 10 * 1024 * 1024 * 1024; # Trigger cleanup at 1GB
		};
	};

	nixpkgs.config.allowUnfree = true;

	hardware.cpu.intel.updateMicrocode = true;
	hardware.enableAllFirmware = true;

	# Configure network connections interactively with nmcli or nmtui.
	networking.hostName = "hxome";
	networking.networkmanager.enable = true;
	networking.firewall.enable = true;
	networking.firewall.allowedTCPPorts = [ 22 ];
	networking.firewall.allowedUDPPorts = [ ];

	## LOCALIZATION
	time.timeZone = "Asia/Kolkata";

	i18n = {
		defaultLocale = "en_US.UTF-8";
		extraLocaleSettings = {
			LC_ADDRESS = "en_US.UTF-8";
			LC_IDENTIFICATION = "en_US.UTF-8";
			LC_MEASUREMENT = "en_US.UTF-8";
			LC_MONETARY = "en_US.UTF-8";
			LC_NAME = "en_US.UTF-8";
			LC_NUMERIC = "en_US.UTF-8";
			LC_PAPER = "en_US.UTF-8";
			LC_TELEPHONE = "en_US.UTF-8";
			LC_TIME = "en_US.UTF-8";
		};
	};

	services.auto-cpufreq = {
		enable = true;
		settings = {
			battery = {
				governor = "powersave";
				energy_performance_preference = "power";
				platform_profile = "low-power";
				turbo = "never";
			};
			charger = {
				governor = "powersave";
				energy_performance_preference = "balance_performance";
				platform_profile = "balanced";
				turbo = "auto";
			};
		};
	};

	# zRAM - Compressed swap in RAM
	zramSwap = {
		enable = true;
		memoryPercent = 30; # Use up to 50% of RAM for zram
	};

	## FONTS
	fonts.packages = with pkgs; [
		comic-mono
		jetbrains-mono
		meslo-lg
		nerd-fonts.comic-shanns-mono
		nerd-fonts.jetbrains-mono
		nerd-fonts.meslo-lg
		nerd-fonts.monaspace
		nerd-fonts.shure-tech-mono
	];

	## VIRTUALIZATION
	virtualisation.podman = {
		enable = true;
		dockerCompat = true;
		defaultNetwork.settings.dns_enabled = true;
	};

	# Define a user account. Don't forget to set a password with ‘passwd’.
	users.users.sachin = {
		isNormalUser = true;
		extraGroups = [ "wheel" "podman" ];
		packages = with pkgs; [
		];
	};

	environment.systemPackages = with pkgs; [
		neovim
		git
		htop
		tmux
		wget
		rsync
		home-manager
	];

	# Enable the OpenSSH daemon.
	services.openssh.enable = true;
	
	system.stateVersion = "26.11";
}
