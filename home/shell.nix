{ config, pkgs, ... }:

{
	programs.bash = {
		enable = true;
	};

	programs.git = {
		enable = true;
		settings.user.name = "holesachin";
		settings.user.email = "holesachin007@gmail.com";
		settings.extraConfig = {
			init.defaultBranch = "main";
			push.autoSetupRemote = true;
		};
	};
}
