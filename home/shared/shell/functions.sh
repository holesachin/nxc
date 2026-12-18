nxup() {
	if [ -z "${1:-}" ]; then
		echo "Usage: nxup <hostname>" >&2
		return 2
	fi

	sudo nixos-rebuild switch --impure --flake "$HOME/nxc#${1}"
}
