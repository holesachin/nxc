{
	description = "NixOS with Home Manager";

	inputs = {
		# Stable NixOS packages
		nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
		
		# Unstable packages (for bleeding-edge software)
		nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
		
		# Zen Browser
		zen-browser.url = "github:youwen5/zen-browser-flake";
		zen-browser.inputs.nixpkgs.follows = "nixpkgs";

		# Fuzzy search for Nix packages
		nix-search-tv.url = "github:3timeslazy/nix-search-tv";
		nix-search-tv.inputs.nixpkgs.follows = "nixpkgs-unstable";

		# Home Manager
		home-manager = {
			url = "github:nix-community/home-manager/release-26.11";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		# Nix User Repository
		nur.url = "github:nix-community/NUR";
		nur.inputs.nixpkgs.follows = "nixpkgs";
	};

	outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, zen-browser, nur, ... } @ inputs:
		let
			system = "x86_64-linux";

			# Stable packages
			pkgs = import nixpkgs {
				inherit system;
				config = { allowUnfree = true; };
			};
			
			# Unstable packages overlay
			overlay-unstable = final: prev: {
				unstable = import nixpkgs-unstable {
					inherit system;
					config = { allowUnfree = true; };
				};
			};
			
		in {
			# NixOS system configuration (Desktop)
			nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
				inherit system;
				specialArgs = { inherit inputs; };
				modules = [ 
					# Add the overlay to make unstable packages available
					({ config, pkgs, ... }: { 
						nixpkgs.overlays = [ overlay-unstable nur.overlays.default ];
					})
					
					./hosts/nixos
					
					# Home Manager integration
					home-manager.nixosModules.home-manager {
						home-manager.useGlobalPkgs = true;
						home-manager.useUserPackages = true;
						home-manager.users.sachin = import ./home/nixos/default.nix;
						home-manager.backupFileExtension = "bak";
						home-manager.extraSpecialArgs = { 
							inherit inputs;
						};
					}
				];
			};

			# NixOS system configuration (Home Lab)
			nixosConfigurations.hxome = nixpkgs.lib.nixosSystem {
				inherit system;
				specialArgs = { inherit inputs; };
				modules = [ 
					# Add the overlay to make unstable packages available
					({ config, pkgs, ... }: { 
						nixpkgs.overlays = [ overlay-unstable nur.overlays.default ];
					})
					
					./hosts/hxome
					
					# Home Manager integration
					home-manager.nixosModules.home-manager {
						home-manager.useGlobalPkgs = true;
						home-manager.useUserPackages = true;
						home-manager.users.sachin = import ./home/hxome/default.nix;
						home-manager.backupFileExtension = "bak";
						home-manager.extraSpecialArgs = { 
							inherit inputs;
						};
					}
				];
			};

			# Standalone Home Manager configuration
			homeConfigurations."sachin@nixos" = home-manager.lib.homeManagerConfiguration {
				pkgs = pkgs;
				extraSpecialArgs = { inherit inputs; };
				modules = [
					({ config, pkgs, ... }: { 
						nixpkgs.overlays = [ overlay-unstable nur.overlays.default ];
					})
				./home/nixos/default.nix
				];
			};

			homeConfigurations."sachin@hxome" = home-manager.lib.homeManagerConfiguration {
				pkgs = pkgs;
				extraSpecialArgs = { inherit inputs; };
				modules = [
					({ config, pkgs, ... }: {
						nixpkgs.overlays = [ overlay-unstable nur.overlays.default ];
					})
					./home/hxome/default.nix
				];
			};

			# Formatter for 'nix fmt'
			formatter.${system} = pkgs.nixpkgs-fmt;

			# Custom packages (optional)
			packages.${system} = {
				# Example: custom script
				# my-script = pkgs.writeShellScriptBin "my-script" ''
				#   echo "Hello from custom package!"
				# '';
			};
		};
}
