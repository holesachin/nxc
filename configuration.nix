{ config, lib, pkgs, ... }:
let
	user = "sachin";
in
{
	imports = [ # Include the results of the hardware scan.
		/etc/nixos/hardware-configuration.nix
	];

	# Use the systemd-boot EFI boot loader.
	boot.loader = {
		efi.canTouchEfiVariables = true;
		efi.efiSysMountPoint = "/boot/efi";
		grub.efiSupport = true;
		grub.device = "nodev";
		grub.useOSProber = true;
		grub.theme = "${pkgs.minimal-grub-theme}";
	};

	# CPU & GPU Drivers
	hardware.cpu.amd.updateMicrocode = true;
	hardware.graphics.enable = true;
	hardware.graphics.enable32Bit = true;

	hardware.enableAllFirmware = true;
	hardware.bluetooth.enable = true;
	hardware.nvidia-container-toolkit.enable = true;

	# Load NVIDIA proprietary drivers
	hardware.nvidia = {
		open = false;                              # Use proprietary NVIDIA drivers instead of open-source nouveau
		modesetting.enable = true;                 # Enable kernel modesetting for better Wayland compatibility
		videoAcceleration = true;                  # Enable video acceleration support (VA-API, VDPAU)
		gsp.enable = true;                         # Use GPU System Processor firmware for newer GPUs (better performance)
		nvidiaSettings = true;                     # Install nvidia-settings GUI application
		package = config.boot.kernelPackages.nvidiaPackages.stable; # Use the stable version of NVIDIA drivers
		
		# Power management (helps with battery life on laptops)
		powerManagement.enable = true;
		powerManagement.finegrained = true;
	};

	# Hybrid GPU
	hardware.nvidia.prime = {
		offload.enable = true;
		offload.enableOffloadCmd = true;
		amdgpuBusId = "PCI:06:00:0";
		nvidiaBusId = "PCI:01:00:0";
	};

	# NVIDIA power management udev rules
	services.udev.extraRules = ''
		# Remove NVIDIA USB xHCI Host Controller devices, if present
		ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x0c0330", ATTR{power/control}="auto", ATTR{remove}="1"
		# Remove NVIDIA USB Type-C UCSI devices, if present
		ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x0c8000", ATTR{power/control}="auto", ATTR{remove}="1"
		# Remove NVIDIA Audio devices, if present
		ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x040300", ATTR{power/control}="auto", ATTR{remove}="1"
	'';

	# Nix optimizations
	nix.optimise.automatic = true;
	nix.optimise.dates = [ "weekly" ];
	nix.gc = {
		automatic = true;
		dates = "weekly";
		options = "--delete-older-than 30d";
	};

	# Additional Nix settings
	nix.settings = {
		experimental-features = [ "nix-command" "flakes" ];
		auto-optimise-store = true;
		# Add binary caches for faster builds
		substituters = [
			"https://cache.nixos.org"
			"https://nix-community.cachix.org"
		];
		trusted-public-keys = [
			"cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
			"nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
		];
	};

	# Power management
	services.thermald.enable = true;
	services.auto-cpufreq.enable = true;
	services.power-profiles-daemon.enable = false; # Conflicts with auto-cpufreq

	# Networking
	networking.hostName = "nixos";
	networking.nftables.enable = true;
	networking.networkmanager.enable = true;
	networking.networkmanager.wifi.powersave = true;
	# networking.nameservers = [ "1.1.1.1" ];

	# XDG Portal
	xdg.portal.enable = true;
	xdg.portal.config.common.default = "hyprland";
	xdg.portal.extraPortals = with pkgs; [ 
		xdg-desktop-portal-hyprland
		xdg-desktop-portal-gtk # Fallback for GTK apps
	];

	# Environment variables for Wayland/NVIDIA
	environment.sessionVariables = {
		# Wayland
		NIXOS_OZONE_WL = "1"; # Enable Wayland for Electron apps
		# NVIDIA
		__NV_PRIME_RENDER_OFFLOAD = "1";
		__NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
		__GLX_VENDOR_LIBRARY_NAME = "nvidia";
		__VK_LAYER_NV_optimus = "NVIDIA_only";
		DRI_PRIME = "1";
	};

	# Enable hyprland
	programs.hyprland = {
		enable = true;
		xwayland.enable = true;
	};

	# Enable the gnome-keyring secrets vault. 
	services.gnome.gnome-keyring.enable = true;

	# Enable greetd and auto login
	services.greetd.enable = true;
	services.greetd.settings = {
		default_session = {
			command = "${pkgs.greetd}/bin/agreety --cmd ${pkgs.bashInteractive}/bin/bash";
			user = "${user}";
		};
		initial_session = {
			command = "${pkgs.hyprland}/bin/Hyprland";
			user = "${user}";
		};
	};

	# Xorg (fallback)
	services.xserver.enable = true;
	services.xserver.autorun = false;
	services.xserver.videoDrivers = [ 
		"nvidia"
		"amdgpu"
	];

	# Docker
	virtualisation.docker.enable = true;
	virtualisation.docker.enableOnBoot = false; # Start only when needed

	# vm
	programs.virt-manager.enable = true;
	users.groups.libvirtd.members = [ "${user}" ];

	# Polkit
	security.polkit.enable = true;

	# Enable Appimage Support
	programs.appimage.enable = true;
	programs.appimage.binfmt = true;

	# Set your time zone.
	time.timeZone = "Asia/Kolkata";

	# Select internationalisation properties.
	i18n.defaultLocale = "en_US.UTF-8";

	i18n.extraLocaleSettings = {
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

	# Allow Unfree Software
	nixpkgs.config.allowUnfree = true;

	# Fonts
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

	# System packages
	environment.systemPackages = with pkgs; [
		cmd-polkit
		curl
		cudatoolkit
		dconf
		ffmpeg-full
		fzf
		gcc
		git
		gnumake
		cmake
		htop
		home-manager
		jq
		libsForQt5.qt5.qtgraphicaleffects
		libsForQt5.qt5.qtquickcontrols
		minimal-grub-theme
		nbfc-linux
		neovim
		unzip
		wget
		zip
		inotify-info
		inotify-tools
		pass
		ncdu
		# Additional useful tools
		pciutils # lspci
		usbutils # lsusb
		nvtopPackages.full # GPU monitoring
	];

	# Configure keymap in X11
	# services.xserver.xkb.layout = "us";
	# services.xserver.xkb.options = "eurosign:e,caps:escape";

	# Enable CUPS to print documents.
	# services.printing.enable = true;

	# Enable sound with PipeWire
	security.rtkit.enable = true;
	services.pipewire = {
		enable = true;
		wireplumber.enable = true;
		alsa.enable = true;
		alsa.support32Bit = true;
		pulse.enable = true;
		# Low latency configuration
		extraConfig.pipewire."92-low-latency" = {
			context.properties = {
				default.clock.rate = 48000;
				default.clock.quantum = 1024;
				default.clock.min-quantum = 512;
				default.clock.max-quantum = 2048;
			};
		};
	};

	# Enable touchpad support (enabled default in most desktopManager).
	# services.libinput.enable = true;

	# Define a user account. Don't forget to set a password with 'passwd'.
	users.users.sachin = {
		isNormalUser = true;
		extraGroups = [ "networkmanager" "wheel" "docker" "video" "audio" ];
		shell = pkgs.zsh;
	};

	# ZSH system-wide
	programs.zsh = {
		enable = true;
		enableCompletion = true;
		autosuggestions.enable = true;
		syntaxHighlighting.enable = true;
	};

	# Other programs
	programs.firefox.enable = true;
	programs.mtr.enable = true;
	programs.gnupg.agent = {
		enable = true;
		enableSSHSupport = true;
	};

	# Direnv for development environments
	programs.direnv.enable = true;

	# Enable dconf (needed for GTK apps)
	programs.dconf.enable = true;

	# Enable Udev
	services.udev = {
		enable = true;
		extraRules = ''
		SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_ONLINE}=="0", RUN+="${pkgs.brightnessctl}/bin/brightnessctl s 21%%"
		SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_ONLINE}=="1", RUN+="${pkgs.brightnessctl}/bin/brightnessctl s 70%%"
		'';
	};

	# Services
	services.openssh.enable = true;
	services.tailscale.enable = true;

	# Trim SSD weekly
	services.fstrim.enable = true;

	# Better file system support
	boot.supportedFilesystems = [ "ntfs" ];

	system.stateVersion = "25.11";
}
