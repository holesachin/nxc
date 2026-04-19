{ config, lib, pkgs, ... }:

let
  user = "sachin";
in
{
  ## HARDWARE CONFIGURATION

  # CPU & GPU Drivers
  hardware = {
    cpu.amd.updateMicrocode = true;
    enableAllFirmware = true;

    # Bluetooth
    bluetooth = {
      enable = true;
      powerOnBoot = false; # Don't auto-enable on boot (battery saving)
      settings = {
        General = {
          Enable = "Source,Sink,Media,Socket";
          Experimental = true;
        };
      };
    };

    # Graphics
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    # NVIDIA Configuration
    nvidia-container-toolkit.enable = true;
    nvidia = {
      open = false;
      modesetting.enable = true;
      videoAcceleration = true;
      gsp.enable = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;

      # Power Management
      powerManagement = {
        enable = true;
        finegrained = true;
      };

      # Hybrid GPU (PRIME)
      prime = {
        offload.enable = true;
        offload.enableOffloadCmd = true;
        amdgpuBusId = "PCI:06:00:0";
        nvidiaBusId = "PCI:01:00:0";
      };
    };
  };

  ## NETWORKING
  networking = {
    hostName = "nixos";
    nftables.enable = true;
    networkmanager = {
      enable = true;
      wifi.powersave = true;
    };
    firewall.enable = false;
    firewall.allowedTCPPorts = [ 6443 2379 2380 ];
  };

  ## LOCALIZATION
  time.timeZone = "Asia/Kolkata";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  ## DISPLAY SERVER & DESKTOP ENVIRONMENT

  # Hyprland (Primary)
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
		package = pkgs.unstable.hyprland ;
  };

	# DWL
	programs.dwl = {
		enable = true;
		package = pkgs.dwl.overrideAttrs (oldAttrs: {
			src = ../../config/dwl;

			buildInputs = with pkgs; [
				wlroots_0_19
				wayland
				wayland-protocols
				libinput
				libxkbcommon
				pixman
				libglvnd
			] ++ (oldAttrs.buildInputs or []);
		});
	};

  # Xorg (Fallback)
  services.xserver = {
    enable = true;
    autorun = false;
    videoDrivers = [ "nvidia" "amdgpu" ];
  };

  # XDG Portal
  xdg.portal = {
    enable = true;
    # config.common.default = "hyprland";
    config.common.default = "gtk";
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
  };

  # Display Manager
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.greetd}/bin/agreety --cmd ${pkgs.bashInteractive}/bin/bash";
        user = "${user}";
      };
      initial_session = {
        # command = "${pkgs.mangowc}/bin/mango -c /home/${user}/.config/mango/config.conf";
        command = "${pkgs.hyprland}/bin/Hyprland";
        # command = "${pkgs.dwl}/bin/dwl-session";
        user = "${user}";
      };
    };
  };

  ## ENVIRONMENT VARIABLES
  environment.sessionVariables = {
    # Wayland
    NIXOS_OZONE_WL = "1";
    # NVIDIA
    __NV_PRIME_RENDER_OFFLOAD = "1";
    __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    __VK_LAYER_NV_optimus = "NVIDIA_only";
    DRI_PRIME = "1";
  };

  ## AUDIO
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    wireplumber.enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    pulse.enable = true;

    # Low latency configuration
    extraConfig.pipewire."92-low-latency" = {
      context.properties = {
        default.clock.rate = 48000;
        default.clock.quantum = 1024;
        default.clock.min-quantum = 512;
        default.clock.max-quantum = 2048;
      };
    };
  };

  ## POWER MANAGEMENT
  services.thermald.enable = true;
  services.auto-cpufreq.enable = true;
  services.power-profiles-daemon.enable = false;

  # zRAM - Compressed swap in RAM
  zramSwap = {
    enable = true;
    memoryPercent = 50; # Use up to 50% of RAM for zram
  };

  ## FONTS
  fonts.packages = with pkgs; [
    comic-mono
    jetbrains-mono
    meslo-lg
    nerd-fonts.comic-shanns-mono
    nerd-fonts.jetbrains-mono
    nerd-fonts.meslo-lg
    nerd-fonts.monaspace
    nerd-fonts.shure-tech-mono
  ];

  ## USER CONFIGURATION
  users.users.sachin = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" "docker" "video" "audio" "docker" ];
    shell = pkgs.zsh;
  };

  ## PROGRAMS
  programs = {
    # Shell
    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
    };

    # Applications
    firefox.enable = true;
    mtr.enable = true;

    obs-studio = {
      enable = true;
      enableVirtualCamera = true;
      package = (pkgs.obs-studio.override {
        cudaSupport = true;
      });
      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-vaapi
        obs-gstreamer
        obs-vkcapture
        waveform
        droidcam-obs
      ];
    };

    # Development Tools
    direnv.enable = true;
    dconf.enable = true;

    # Security
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    # Application Support
    appimage = {
      enable = true;
      binfmt = true;
    };

    # Virtualization
    virt-manager.enable = true;
  };

  ## K3S
	# services.k3s = {
	# 	enable = true;
	# 	role = "server";
	# 	nodeName = "victus";
	# 	serverAddr = "https://192.168.31.101:6443";
	# 	tokenFile = "/home/sachin/.k3s-token";
	# 	# extraFlags = toString [
	# 	# 	"--write-kubeconfig-mode \"0644\""
	# 	# ];
	# };

  ## VIRTUALIZATION
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
    package = pkgs.unstable.docker;
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu.vhostUserPackages = with pkgs; [ virtiofsd ];
  };

  users.groups.libvirtd.members = [ "${user}" ];

  ## SECURITY
  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;

  # NBFC Config
  environment.etc."nbfc/nbfc.json".text = builtins.toJSON {
    SelectedConfigId = "HP Victus 15-fb0xxx";
  };

  # Enable NBFC
  systemd.services.nbfc_service = {
    enable = true;
    description = "Fan Controll HP Victus 15-fb0xxx";
    serviceConfig.Type = "simple";
    path = [pkgs.kmod];
    script = "${pkgs.nbfc-linux}/bin/nbfc_service --config-file /etc/nbfc/nbfc.json";
    wantedBy = ["multi-user.target"];
  };

	services.sunshine = {
		enable = true;
		autoStart = true;
	};

	# services.llama-cpp = {
	# 	enable = true;
	# 	package = pkgs.unstable.llama-cpp.override { cudaSupport = true; };
	# 	model =  "/home/sachin/.cache/llama.cpp/ggml-org_gemma-3-1b-it-GGUF_gemma-3-1b-it-Q4_K_M.gguf";
	# 	openFirewall = false;
	# 	port = 11433;
	# 	extraFlags = [
	# 		"-ngl" "99"
	# 		"-t" "12" "-tb" "12"
	# 	];
	# };
	
  ## SERVICES
  services = {
    # Network Services
    openssh.enable = true;
    tailscale.enable = true;

    # QEMU
    qemuGuest.enable = true;
    spice-vdagentd.enable = true;

    # System Maintenance
    fstrim.enable = true;

    # Device Management
    udev = {
      enable = true;
      # Brightness control on AC/Battery
      extraRules = ''
        SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_ONLINE}=="0", RUN+="${pkgs.brightnessctl}/bin/brightnessctl s 21%%"
        SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_ONLINE}=="1", RUN+="${pkgs.brightnessctl}/bin/brightnessctl s 70%%"

        # NVIDIA power management
        ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x0c0330", ATTR{power/control}="auto", ATTR{remove}="1"
        ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x0c8000", ATTR{power/control}="auto", ATTR{remove}="1"
        ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x040300", ATTR{power/control}="auto", ATTR{remove}="1"
      '';
    };
  };
}
