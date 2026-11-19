{ config, lib, pkgs, ... }:

let
	user = "sachin";
in
	{
	## HARDWARE CONFIGURATION

	# CPU & GPU Drivers
	hardware = {
		cpu.amd.updateMicrocode = true;
		enableAllFirmware = true;

		# Bluetooth
		bluetooth = {
			enable = true;
			powerOnBoot = true;
			settings = {
				General = {
					Experimental = true;
					FastConnectable = true;
					ControllerMode = "bredr";
				};
				Policy = {
					AutoEnable = "true";
				};
			};
		};

		# Graphics
		graphics = {
			enable = true;
			enable32Bit = true;
		};

		# NVIDIA Configuration
		nvidia-container-toolkit.enable = true;
		nvidia = {
			open = false;
			modesetting.enable = true;
			package = config.boot.kernelPackages.nvidiaPackages.stable;

			# Power Management
			powerManagement = {
				enable = true;
				finegrained = true;
			};

			# Hybrid GPU (PRIME)
			prime = {
				offload.enable = true;
				offload.enableOffloadCmd = true;
				# lspci 0000:06:00.0 / 0000:01:00.0, expressed in NixOS's
				# decimal PRIME format (PCI:<bus>@<domain>:<device>:<function>).
				amdgpuBusId = "PCI:6@0:0:0";
				nvidiaBusId = "PCI:1@0:0:0";
			};
		};
	};

	## NETWORKING
	networking = {
		hostName = "nixos";
		nftables.enable = true;
		networkmanager = {
			enable = true;
			wifi.powersave = true;
			dns = "dnsmasq";
		};
		firewall.enable = false;
		firewall.allowedTCPPorts = [ 6443 2379 2380 ];
	};

	virtualisation.waydroid.enable = true;

	environment.etc."NetworkManager/dnsmasq.d/dev.conf".text = ''
		address=/snailsec.com/172.16.10.21
	'';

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

	## DISPLAY SERVER & DESKTOP ENVIRONMENT

	# Hyprland (Primary)
	programs.hyprland = {
		enable = true;
		xwayland.enable = true;
	};

	programs.nix-ld.enable = true;

	# DWL
	# programs.dwl = {
	# 	enable = true;
	# 	package = pkgs.dwl.overrideAttrs (oldAttrs: {
	# 		src = ../../config/dwl;
	#
	# 		buildInputs = with pkgs; [
	# 			wlroots_0_19
	# 			wayland
	# 			wayland-protocols
	# 			libinput
	# 			libxkbcommon
	# 			pixman
	# 			libglvnd
	# 		] ++ (oldAttrs.buildInputs or []);
	# 	});
	# };

	# Xorg (Fallback)
	services.xserver = {
		enable = true;
		autorun = false;
		videoDrivers = [ "amdgpu" "nvidia" ];
	};

	# XDG Portal
	xdg.portal = {
		enable = true;
		config.common.default = "hyprland";
		# config.common.default = "gtk";
		extraPortals = with pkgs; [
			xdg-desktop-portal-hyprland
		];
	};

	# Display Manager
	services.greetd = {
		enable = true;
		settings = {
			default_session = {
				command = "${pkgs.greetd}/bin/agreety --cmd ${pkgs.bashInteractive}/bin/bash";
				user = "${user}";
			};
			initial_session = {
				command = "${pkgs.hyprland}/bin/start-hyprland";
				# command = "${pkgs.mangowc}/bin/mango -c /home/${user}/.config/mango/config.conf";
				# command = "${pkgs.dwl}/bin/dwl-session";
				user = "${user}";
			};
		};
	};

	## ENVIRONMENT VARIABLES
	environment.sessionVariables = {
		# Wayland
		NIXOS_OZONE_WL = "1";
		# AMD renders the desktop; keep NVIDIA available for its display outputs.
		# Use nvidia-offload for applications that should render on NVIDIA.
		AQ_DRM_DEVICES = "/dev/dri/amd-igpu:/dev/dri/nvidia-dgpu";
	};

	environment.shellAliases = {
		vim = "nvim";
		vi = "nvim";
		nixup = "
		sudo nix-env -p /nix/var/nix/profiles/system --delete-generations +3
		sudo nix-collect-garbage
		sudo nixos-rebuild switch --impure --flake ~/nxc#nixos
			";
		hmup = "home-manager switch --impure --flake ~/nxc#sachin";
		arch = "distrobox enter arch -- ";
	};

	## AUDIO
	security.rtkit.enable = true;

	services.pipewire = {
		enable = true;
		wireplumber.enable = true;
		alsa = {
			enable = true;
			support32Bit = true;
		};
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

	## POWER MANAGEMENT
	services.thermald.enable = false;
	services.power-profiles-daemon.enable = false;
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

	## PROCESS / RESOURCE GUARDRAILS
	# A runaway script can fork thousands of processes and exhaust RAM, which
	# previously caused multi-minute global OOM storms and a frozen desktop.
	# Cap process counts so the offender fails fast instead of the whole machine.
	systemd = {
		settings.Manager.DefaultTasksMax = 4096;
		slices."user".sliceConfig.TasksMax = 4096;

		# Kill the offending cgroup under memory pressure instead of letting the
		# kernel run a global OOM storm.
		oomd = {
			enable = true;
			enableUserSlices = true;
		};

		# RLIMIT_NPROC for services started by the user manager.
		user.extraConfig = ''
			DefaultLimitNPROC=4096
		'';
	};

	# Applies to the graphical session started by greetd (pam_limits).
	security.pam.loginLimits = [
		{ domain = "*"; type = "soft"; item = "nproc"; value = "2048"; }
		{ domain = "*"; type = "hard"; item = "nproc"; value = "4096"; }
	];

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

	## USER CONFIGURATION
	users.users.sachin = {
		isNormalUser = true;
		extraGroups = [ "networkmanager" "wheel" "docker" "video" "audio" "docker" ];
		shell = pkgs.zsh;
	};

	## PROGRAMS
	programs = {
		# Shell
		zsh = {
			enable = true;
			enableCompletion = true;
			autosuggestions.enable = true;
			syntaxHighlighting.enable = true;
		};

		# Applications
		# firefox.enable = true;
		mtr.enable = true;

		obs-studio = {
			enable = true;
			enableVirtualCamera = true;
			package = (pkgs.obs-studio.override {
				cudaSupport = true;
			});
			plugins = with pkgs.obs-studio-plugins; [
				wlrobs
				obs-backgroundremoval
				obs-pipewire-audio-capture
				obs-vaapi
				waveform
				droidcam-obs
			];
		};

		# Development Tools
		direnv.enable = true;
		dconf.enable = true;

		# Security
		gnupg.agent = {
			enable = true;
			enableSSHSupport = true;
		};

		# Application Support
		appimage = {
			enable = true;
			binfmt = true;
		};

		# Virtualization
		virt-manager.enable = true;
	};

	## VIRTUALIZATION
	virtualisation.docker = {
		enable = true;
		enableOnBoot = false;
		package = pkgs.unstable.docker;
		daemon.settings.data-root = "/home/docker";
	};

	virtualisation.libvirtd = {
		enable = true;
		qemu.vhostUserPackages = with pkgs; [ virtiofsd ];
	};

	users.groups.libvirtd.members = [ "${user}" ];

	## SECURITY
	security.polkit.enable = true;
	services.gnome.gnome-keyring.enable = true;

	# NBFC Config
	environment.etc."nbfc/victus-reactive.json".source = ../../config/nbfc/victus-reactive.json;
	environment.etc."nbfc/nbfc.json".text = builtins.toJSON {
		SelectedConfigId = "/etc/nbfc/victus-reactive.json";
	};

	# Enable NBFC
	systemd.services.nbfc_service = {
		enable = true;
		description = "Fan Controll HP Victus 15-fb0xxx";
		restartTriggers = [
			config.environment.etc."nbfc/nbfc.json".source
			config.environment.etc."nbfc/victus-reactive.json".source
		];
		serviceConfig.Type = "simple";
		path = [pkgs.kmod];
		script = "${pkgs.nbfc-linux}/bin/nbfc_service --config-file /etc/nbfc/nbfc.json";
		wantedBy = ["multi-user.target"];
	};

	## SERVICES
	services = {
		# Network Services
		openssh.enable = true;
		tailscale.enable = true;

		# QEMU
		qemuGuest.enable = true;
		spice-vdagentd.enable = true;

		# Latency-aware CPU scheduler (sched-ext). Keeps the desktop responsive
		# when a heavy task is runnable; falls back to EEVDF if it exits.
		scx = {
			enable = true;
			scheduler = "scx_lavd";
		};

		hyprwhspr-rs.enable = true;
		hyprwhspr-rs.package = pkgs.unstable.hyprwhspr-rs;

		# System Maintenance
		fstrim.enable = true;

		# Device Management
		udev = {
			enable = true;
			# Brightness control on AC/Battery
			extraRules = ''
				SUBSYSTEM=="power_supply", KERNEL=="ACAD", ENV{POWER_SUPPLY_ONLINE}=="0", RUN+="${pkgs.sudo}/bin/sudo -u sachin /home/sachin/.local/xbin/powersave battery"
				SUBSYSTEM=="power_supply", KERNEL=="ACAD", ENV{POWER_SUPPLY_ONLINE}=="1", RUN+="${pkgs.sudo}/bin/sudo -u sachin /home/sachin/.local/xbin/powersave ac"

				# Stable GPU paths for Hyprland (exclude connectors and simpledrm).
				SUBSYSTEM=="drm", KERNEL=="card[0-9]", KERNELS=="0000:06:00.0", DRIVERS=="amdgpu", SYMLINK+="dri/amd-igpu"
				SUBSYSTEM=="drm", KERNEL=="card[0-9]", KERNELS=="0000:01:00.0", DRIVERS=="nvidia", SYMLINK+="dri/nvidia-dgpu"
			'';
		};
	};
}
