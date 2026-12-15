# IPv4 multi-WAN

`multi-wan.service` polls the NetworkManager state and IPv4 routes for `eno1`,
`wlo1`, and `enp6s0f3u1`. An uplink needs an active connection, a global IPv4
address, and a gateway on its main-table default route. The service resolves
`one.one.one.one` and `dns.google` using the host resolver, then sends ICMP
probes over each candidate uplink using its own routing table. A reply from
either target qualifies the uplink. Checks run in parallel, with five seconds
between rounds. If every uplink fails the checks, new flows use normal routing.

The service assigns eligible new host IPv4 connections round-robin in nftables.
Conntrack marks pin flows and inbound replies to their WAN. Source masquerading
uses the chosen egress interface. Each update replaces only the service's
nftables table in a single transaction and retains conntrack entries. IP policy
rules prioritize Tailscale and more-specific main-table routes ahead of the WAN
defaults. DNS on port 53, private and local destinations, forwarded VM and
container traffic, and IPv6 use their existing routing.

## Activate and test

Run from the repository root.

```sh
nix flake check --impure
nix build --impure --no-link .#nixosConfigurations.nixos.config.system.build.toplevel
sudo nixos-rebuild switch --impure --flake .#nixos
```

With at least two uplinks connected, check the healthy list and generate several
independent IPv4 connections. The per-interface masquerade counters show which
links carried them, including when both links share a public address. Counters
reset when the table is replaced after a change in routes or health.

```sh
systemctl status multi-wan.service
journalctl -u multi-wan.service -b
ip -4 rule show
for attempt in 1 2 3 4 5 6; do
  curl -4fsS --max-time 10 https://example.com/ -o /dev/null
done
sudo nft list chain ip nxc_multi_wan srcnat
```

Unplug one uplink or disconnect its NetworkManager profile. Watch the journal
and repeat the requests after the healthy list updates. Reconnect it and verify
that it rejoins the pool. Test upstream failure by disconnecting a router's
WAN while leaving its link to the host up. Use a local console to test disconnects.

```sh
journalctl -fu multi-wan.service
getent ahostsv4 snailsec.com
ip -6 route show default
```

Check a known LAN service and a reachable Tailscale peer as well. If you have an
IPv6 default route, test an IPv6 request with `curl -6 https://example.com/`.

## Roll back

Stop the service to remove its nftables table, policy rules, and routing tables.
Start it to resume balancing. To restore the previous NixOS generation, use
`--rollback`.

```sh
sudo systemctl stop multi-wan.service
sudo nixos-rebuild switch --rollback
```

## Limits

- Each connection uses one link. Equal connection counts can still produce uneven
  bandwidth use. Ethernet and Wi-Fi on the same router can share the same upstream.
- Sessions on a failed or renumbered WAN may need to reconnect. A session can also
  lose its local socket address if the interface Linux initially used for source
  selection loses that address, even when masquerading chose another WAN.
- Health checks measure ICMP reachability. ICMP filtering can exclude a usable
  uplink, and captive portals can allow ICMP while blocking applications.
- The service reserves IPv4 tables `40101`–`40103`, rule priorities `1101`–`1103`,
  `10901`–`10903`, and `11000`–`11003`, and mark bits `0x1f000000`.
