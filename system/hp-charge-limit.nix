{ config, pkgs, ... }:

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
in
	{
	boot.extraModulePackages = [ config.boot.kernelPackages.acpi_call ];
	boot.kernelModules = [ "acpi_call" ];

	environment.systemPackages = [ hpChargeLimit pkgs.acpica-tools ];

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
}
