{
	description = "NixOS with Home Manager";

	inputs = {
		# Stable NixOS packages
		nixpkgs.url = "github:nixos/nixpkgs/nixos-25.11";
		
		# Unstable packages (for bleeding-edge software)
		nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
		
		# Zen Browser
		zen-browser.url = "github:0xc000022070/zen-browser-flake";
		zen-browser.inputs.nixpkgs.follows = "nixpkgs";
		
		# Home Manager
		home-manager = {
			url = "github:nix-community/home-manager/release-25.11";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		# Optional but useful inputs (uncomment to enable):
		
		# Hyprland (if you want latest version instead of nixpkgs)
		# hyprland.url = "github:hyprwm/Hyprland";
		# hyprland.inputs.nixpkgs.follows = "nixpkgs";
		
		# NUR (Nix User Repository) - community packages
		# nur.url = "github:nix-community/NUR";
		
		# Secrets management
		# sops-nix.url = "github:Mic92/sops-nix";
		# sops-nix.inputs.nixpkgs.follows = "nixpkgs";
		
		# Better Neovim plugins
		# nixvim.url = "github:nix-community/nixvim";
		# nixvim.inputs.nixpkgs.follows = "nixpkgs";
	};

	outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, zen-browser, ... } @ inputs:
		let
			system = "x86_64-linux";
			
			# Stable packages
			pkgs = import nixpkgs {
				inherit system;
				config = {
					allowUnfree = true;
				};
			};
			
			# Unstable packages overlay
			overlay-unstable = final: prev: {
				unstable = import nixpkgs-unstable {
					inherit system;
					config = {
						allowUnfree = true;
					};
				};
			};
			
		in {
			# NixOS system configuration
			nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
				inherit system;
				specialArgs = { 
					inherit inputs;
					inherit system;
				};
				modules = [ 
					# Add the overlay to make unstable packages available
					({ config, pkgs, ... }: { 
						nixpkgs.overlays = [ overlay-unstable ];
					})
					
					./configuration.nix
					
					# Home Manager integration
					home-manager.nixosModules.home-manager {
						home-manager.useGlobalPkgs = true;
						home-manager.useUserPackages = true;
						home-manager.users.sachin = import ./home.nix;
						home-manager.backupFileExtension = "backup";
						home-manager.extraSpecialArgs = { 
							inherit inputs;
							inherit system;
						};
					}
				];
			};

			# Standalone Home Manager configuration (optional)
			# Useful for non-NixOS systems or testing
			homeConfigurations.sachin = home-manager.lib.homeManagerConfiguration {
				pkgs = pkgs;
				extraSpecialArgs = { 
					inherit inputs;
					inherit system;
				};
				modules = [
					({ config, pkgs, ... }: { 
						nixpkgs.overlays = [ overlay-unstable ];
					})
					./home.nix
				];
			};

			# Development shells (optional but very useful)
			devShells.${system} = {
				# Default development shell
				default = pkgs.mkShell {
					buildInputs = with pkgs; [
						nixpkgs-fmt
						nil # Nix LSP
						statix # Nix linter
						deadnix # Find dead Nix code
					];
					shellHook = ''
						echo "NixOS development environment loaded"
						echo "Available commands:"
						echo "  - nixpkgs-fmt: Format Nix files"
						echo "  - nil: Nix Language Server"
						echo "  - statix: Nix linter"
						echo "  - deadnix: Find unused Nix code"
					'';
				};

				# Go development shell
				go = pkgs.mkShell {
					buildInputs = with pkgs; [
						go
						gotools
						gopls
						go-migrate
						sqlc
						air
					];
				};

				# Python development shell
				python = pkgs.mkShell {
					buildInputs = with pkgs; [
						python314
						python314Packages.pip
						python314Packages.virtualenv
						uv
					];
				};

				# Node.js development shell
				node = pkgs.mkShell {
					buildInputs = with pkgs; [
						nodejs
						pnpm
						yarn
						nodePackages.typescript-language-server
					];
				};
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
