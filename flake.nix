{
	description = "NixOS with Home Manager";

	inputs = {
		# Stable NixOS packages
		nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
		
		# Unstable packages (for bleeding-edge software)
		nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
		
		# Zen Browser
		zen-browser.url = "github:youwen5/zen-browser-flake";
		zen-browser.inputs.nixpkgs.follows = "nixpkgs";

		# Voxtype: Vulkan Whisper build and GTK4 OSD
		voxtype.url = "github:peteonrails/voxtype/v1.0.1";
		voxtype.inputs.nixpkgs.follows = "nixpkgs-unstable";
		
		# Home Manager
		home-manager = {
			url = "github:nix-community/home-manager/release-26.05";
			inputs.nixpkgs.follows = "nixpkgs";
		};
	};

	outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, zen-browser, ... } @ inputs:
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
						nixpkgs.overlays = [ overlay-unstable ];
					})
					
					/home/sachin/nxc/hosts/nixos/default.nix
					
					# Home Manager integration
					home-manager.nixosModules.home-manager {
						home-manager.useGlobalPkgs = true;
						home-manager.useUserPackages = true;
						home-manager.users.sachin = import /home/sachin/nxc/home/default.nix;
						home-manager.backupFileExtension = "bak";
						home-manager.extraSpecialArgs = { 
							inherit inputs;
						};
					}
				];
			};

			# Alternate desktop profile for the same machine, to slim down separately.
			nixosConfigurations.zspace = nixpkgs.lib.nixosSystem {
				inherit system;
				specialArgs = { inherit inputs; };
				modules = [
					({ config, pkgs, ... }: {
						nixpkgs.overlays = [ overlay-unstable ];
					})

					./hosts/zspace/default.nix

					home-manager.nixosModules.home-manager {
						home-manager.useGlobalPkgs = true;
						home-manager.useUserPackages = true;
						home-manager.users.sachin = import ./home/zspace.nix;
						home-manager.backupFileExtension = "bak";
						home-manager.extraSpecialArgs = {
							inherit inputs;
						};
					}
				];
			};

			# NixOS system configuration (hxpine - headless server)
			nixosConfigurations.hxpine = nixpkgs.lib.nixosSystem {
				inherit system;
				specialArgs = { inherit inputs; };
				modules = [ 
					/home/sachin/nxc/hosts/hxpine/default.nix
				];
			};

			# Standalone Home Manager configuration (optional)
			# Useful for non-NixOS systems or testing
			homeConfigurations.sachin = home-manager.lib.homeManagerConfiguration {
				pkgs = pkgs;
				extraSpecialArgs = { inherit inputs; };
				modules = [
					({ config, pkgs, ... }: { 
						nixpkgs.overlays = [ overlay-unstable ];
					})
					/home/sachin/nxc/home/default.nix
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
