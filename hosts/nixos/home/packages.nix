{ pkgs, inputs, ... }:

{
  home.packages = with pkgs; [
		acpi
		alacritty
		# android-studio
		android-tools
		# aria2
		bat
		brightnessctl
		# bun
		# cliphist
		# cobra-cli
		dash
		fastfetch
		# firefox
		fd
		# gh
		# gnome-disk-utility
		go
		gopls
		# gparted
		# gum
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
		nil
		noctalia
		nixpkgs-fmt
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
		scrcpy
		sqlc
		swayimg
		static-web-server
		tmux
		trash-cli
		typescript-language-server
		# unstable.ghostty
		# unstable.lmstudio
		# unstable.mango
		unstable.opencode
		unstable.codex
		unstable.antigravity-cli
		unstable.brave-origin
		unstable.handy
		uv
		waypipe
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
