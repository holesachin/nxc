{ pkgs, inputs, ... }:

{
	home.packages = with pkgs; [ fzf ];
}
