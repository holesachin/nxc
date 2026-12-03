{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Basics
    git
    curl
    wget
    vim
    htop
    jq

    # Build tools
    gnumake
    gcc
  ];

  ## K3S
  services.k3s = {
    enable = true;
    role = "server";
    # clusterInit = true; # Only on first server
  };

  ## NETWORKING
  networking = {
    hostName = "hxpine";
    firewall.enable = true;
    firewall.allowedTCPPorts = [ 22 80 443 6443 2379 2380 ];
    firewall.allowedUDPPorts = [ 8472 ]; # k3s Flannel
  };

  ## OPENSSH
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
    };
  };

  ## USER
  users.users.sachin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      # TODO: Add your SSH public key
    ];
  };
}
