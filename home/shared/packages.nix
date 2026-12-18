{ pkgs, inputs, ... }:

let
	nixSearchTv = pkgs.unstable.buildGoModule {
		pname = "nix-search-tv";
		version = "unstable";
		src = inputs.nix-search-tv;
		vendorHash = "sha256-SSKDo4A8Nhvylghrw6d7CdHpZ7jObEr5V3r0Y9cH80Y=";
		subPackages = [ "cmd/nix-search-tv" ];
		env.GOEXPERIMENT = "jsonv2";
		meta = {
			description = "Fuzzy search for Nix packages";
			homepage = "https://github.com/3timeslazy/nix-search-tv";
			mainProgram = "nix-search-tv";
		};
	};
	nixSearch = pkgs.writeShellApplication {
		name = "ns";
		runtimeInputs = [ nixSearchTv pkgs.fzf pkgs.tmux ];
		text = ''
			nix-search-tv print | fzf --tmux "70%" --preview 'nix-search-tv preview {}' --scheme history
		'';
	};
in
{
	home.packages = with pkgs; [ nixSearchTv nixSearch fzf ];
}
