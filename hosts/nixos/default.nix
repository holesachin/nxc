{ config, lib, pkgs, ... }:

let
	hpChargeLimit = pkgs.stdenvNoCC.mkDerivation rec {
		pname = "hp-charge-limit-rs";
		version = "0.6.3";
		src = pkgs.fetchurl {
			url = "https://github.com/kralonur/${pname}/releases/download/v${version}/${pname}-v${version}-x86_64-unknown-linux-musl.tar.gz";
			hash = "sha256-bQw1P3dS47TR29hBfKN1mIajskfbEg6CWRbgnoxdDW0=";
		};
		dontBuild = true;
		installPhase = ''
			runHook preInstall
			install -Dm755 hp-charge-limit-rs "$out/bin/hp-charge-limit-rs"
			install -Dm644 -t "$out/share/licenses/${pname}" LICENSE-APACHE LICENSE-MIT
			runHook postInstall
		'';
		meta = {
			description = "HP laptop battery charge limiter";
			homepage = "https://github.com/kralonur/hp-charge-limit-rs";
			license = with pkgs.lib.licenses; [ mit asl20 ];
			mainProgram = "hp-charge-limit-rs";
			platforms = [ "x86_64-linux" ];
		};
	};
	interfaces = [ "eno1" "wlo1" "enp6s0f3u1" ];
	interfaceArgs = lib.escapeShellArgs interfaces;
	multiWan = pkgs.writeShellApplication {
		name = "multi-wan";
		runtimeInputs = with pkgs; [ coreutils glibc.getent iproute2 iputils jq networkmanager nftables ];
		text = builtins.readFile ./scripts/multi-wan.sh;
	};
in

{
	imports = [
		/etc/nixos/hardware-configuration.nix
		./system.nix
		./package.nix
	];

	environment.systemPackages = [ hpChargeLimit ];

	boot.extraModulePackages = [ config.boot.kernelPackages.acpi_call ];
	boot.kernelModules = [ "acpi_call" ];

	systemd.services.hp-charge-limit-rs = {
		description = "HP battery charge limiter";
		wantedBy = [ "multi-user.target" ];
		after = [ "systemd-modules-load.service" ];
		path = [ pkgs.acpica-tools pkgs.systemd ];
		serviceConfig = {
			ExecStart = "${hpChargeLimit}/bin/hp-charge-limit-rs daemon --start 60 --stop 75 --run-mode inhibit --off-mode auto --notify false";
			Restart = "on-failure";
			RestartSec = 5;
			TimeoutStopSec = 135;
			StateDirectory = "hp-charge-limit-rs";
			ProtectSystem = "full";
			ProtectHome = true;
			PrivateTmp = true;
			NoNewPrivileges = true;
		};
	};

	boot.kernel.sysctl = lib.genAttrs (map (name: "net.ipv4.conf.${name}.rp_filter") interfaces) (_: 2);
	systemd.services.multi-wan = {
		description = "Balance host IPv4 connections across healthy WANs";
		wantedBy = [ "multi-user.target" ];
		wants = [ "NetworkManager.service" "nftables.service" ];
		after = [ "NetworkManager.service" "nftables.service" ];
		serviceConfig = {
			ExecStart = "${lib.getExe multiWan} run ${interfaceArgs}";
			ExecStopPost = "${lib.getExe multiWan} stop ${interfaceArgs}";
			Restart = "on-failure";
			RestartSec = "5s";
		};
	};

	## BOOT CONFIGURATION
	boot = {
		kernelParams = [
			"amdgpu.gttsize=3072"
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
