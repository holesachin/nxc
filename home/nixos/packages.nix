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
  home.packages = with pkgs; [
		nixSearchTv 
		nixSearch
		acpi
		alacritty
		# android-studio
		android-tools
		aria2
		bat
		brightnessctl
		bun
		cobra-cli
		dash
		fastfetch
		firefox
		fd
		go
		gopls
		hyprpicker
		hyprshot
		imagemagick
		impala  
		jujutsu
		jjui
		k9s
		kitty
		lazygit
		lf
		libsForQt5.qt5ct
		libsForQt5.qtstyleplugin-kvantum
		lua
		lua-language-server
		lua53Packages.luarocks
		caja
		mpv
		neovide
		nil
		nixpkgs-fmt
		odin
		ols
		nodejs
		nwg-displays
		nwg-look
		pcmanfm
		pgcli
		pgweb
		pnpm
		pulsemixer
		python314
		ripgrep
		rofi
		seahorse
		scrcpy
		sqlc
		goose
		swayimg
		static-web-server
		tmux
		trash-cli
		typescript-language-server
		unstable.opencode
		unstable.codex
		unstable.antigravity-cli
		unstable.brave-origin
		unstable.handy
		unstable.noctalia
		unstable.ghostty
		uv
		webkitgtk_6_0 
		gtk4
		waypipe
		wails3
		wf-recorder
		wiremix
		wl-clipboard
		wlr-randr
		wireguard-tools
		xmlstarlet
		yt-dlp
		zathura
		zathuraPkgs.zathura_pdf_poppler
		zed-editor
		zoxide
  ] ++ [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
