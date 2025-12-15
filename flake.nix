{
	description = "NixOS with Home Manager";

	inputs = {
		nixpkgs.url = "nixpkgs/nixos-25.11";
		zen-browser.url = "github:0xc000022070/zen-browser-flake";
		home-manager.url = "github:nix-community/home-manager/release-25.11";
		home-manager.inputs.nixpkgs.follows = "nixpkgs";
	};

	outputs = { self, nixpkgs, home-manager, zen-browser, ... } @ inputs:

		let
			system = "x86_64-linux";
		in 

			{
			# Nixos system config
			nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
				specialArgs = { 
					inherit inputs system;
				};
				modules = [ 
					{ nixpkgs.hostPlatform = system; }
					./configuration.nix
					home-manager.nixosModules.home-manager {
						home-manager.useGlobalPkgs = true;
						home-manager.useUserPackages = true;
						home-manager.users.sachin = import ./home.nix;
						home-manager.backupFileExtension = "backup";
						home-manager.extraSpecialArgs = { inherit inputs system; };
					}
				];
			};
		};
}
