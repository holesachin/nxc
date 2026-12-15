{ lib, pkgs, ... }:

let
  interfaces = [ "eno1" "wlo1" "enp6s0f3u1" ];
  interfaceArgs = lib.escapeShellArgs interfaces;
  multiWan = pkgs.writeShellApplication {
    name = "multi-wan";
    runtimeInputs = with pkgs; [ coreutils glibc.getent iproute2 iputils jq networkmanager nftables ];
    text = builtins.readFile ./multi-wan.sh;
  };
in
{
  # Linux uses the maximum of the global and per-interface settings. Loose
  # validation allows replies on a WAN other than the current main default.
  boot.kernel.sysctl = lib.genAttrs (map (name: "net.ipv4.conf.${name}.rp_filter") interfaces) (_: 2);

  systemd.services.multi-wan = {
    description = "Balance host IPv4 connections across healthy WANs";
    wantedBy = [ "multi-user.target" ];
    wants = [ "NetworkManager.service" "nftables.service" ];
    after = [ "NetworkManager.service" "nftables.service" ];
    serviceConfig = {
      ExecStart = "${lib.getExe multiWan} run ${interfaceArgs}";
      ExecStopPost = "${lib.getExe multiWan} stop ${interfaceArgs}";
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };
}
