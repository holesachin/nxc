command=$1
shift
interfaces=("$@")
mask=0x0f000000
wan_bit=0x08000000
probe_mask=0x1f000000
table_name=nxc_multi_wan
export LC_ALL=C

declare -a marks probe_marks tables
for i in "${!interfaces[@]}"; do
  printf -v 'marks[i]' '0x%08x' "$(((i + 1) << 24 | wan_bit))"
  printf -v 'probe_marks[i]' '0x%08x' "$((marks[i] | 0x10000000))"
  tables[i]=$((40101 + i))
done

# The probe rules precede VPN rules. Normal connections respect VPN rules and
# all more-specific routes in main before the WAN defaults are consulted.
policy_rules() {
  local operation=$1 i
  ip -4 rule "$operation" pref 11000 fwmark "$wan_bit/$wan_bit" lookup main suppress_prefixlength 0
  for i in "${!interfaces[@]}"; do
    ip -4 rule "$operation" pref "$((1101 + i))" fwmark "${probe_marks[i]}/$probe_mask" lookup "${tables[i]}"
    # oif in the policy database matches sockets explicitly bound to a device.
    ip -4 rule "$operation" pref "$((10901 + i))" fwmark "$wan_bit/$wan_bit" oif "${interfaces[i]}" lookup main
    ip -4 rule "$operation" pref "$((11001 + i))" fwmark "${marks[i]}/$mask" lookup "${tables[i]}"
  done
}

if [[ $command == stop ]]; then
  status=0
  nft "destroy table ip $table_name" || status=1
  policy_rules del 2>/dev/null || true
  for table in "${tables[@]}"; do
    ip -4 route flush table "$table" 2>/dev/null || true
  done
  exit "$status"
fi

for table in "${tables[@]}"; do
  # Keep existing marked flows on their original WAN, even during a disconnect.
  ip -4 route replace unreachable default table "$table" metric 32767
done
policy_rules add

probe_addresses=()
probe_hosts=(one.one.one.one dns.google)
next_dns_lookup=0
last_rules=
last_healthy='unset'

refresh_route() {
  local i=$1 dev=${interfaces[$1]} table=${tables[$1]}
  local gateway source addresses current link_route
  current=$(ip -4 -j route show table "$table" default | jq -r '
    first(.[] | select(.metric == 10)) // empty | [.dev, .gateway, .prefsrc] | join(" ")
  ')
  link_route=$(jq -r --arg dev "$dev" '
    map(select(.dst == "default" and .dev == $dev and .gateway
      and ((.flags // []) | index("linkdown") | not)))
    | sort_by(.metric // 0) | first // empty | [.gateway, (.prefsrc // "")] | join(" ")
  ' <<< "$main_routes")
  if [[ $'\n'$devices$'\n' == *$'\n'"$dev:connected"$'\n'* && -n $link_route ]]; then
    read -r gateway source <<< "$link_route"
    if addresses=$(ip -4 -j address show dev "$dev" scope global 2>/dev/null); then
      source=$(jq -r --arg preferred "$source" '
        [.[].addr_info[].local] | (map(select(. == $preferred)) + .) | first // empty
      ' <<< "$addresses")
      if [[ -n $source ]]; then
        if [[ $current != "$dev $gateway $source" ]]; then
          # An on-link nexthop also works with DHCP off-subnet gateways.
          ip -4 route replace default via "$gateway" dev "$dev" onlink src "$source" table "$table" metric 10 || return 0
        fi
        candidates+=("$i")
        return 0
      fi
    fi
  fi
  if [[ -n $current ]]; then
    ip -4 route del default table "$table" metric 10 || true
  fi
}

probe() {
  local i=$1 target
  for target in "${probe_addresses[@]}"; do
    if ping -4 -n -q -c 1 -W 1 -I "${interfaces[i]}" -m "$((probe_marks[i]))" "$target" >/dev/null 2>&1; then
      return 0
    fi
  done
  return 1
}

render_rules() {
  local i selection=() uplinks=() count=${#healthy[@]}
  for i in "${!interfaces[@]}"; do uplinks+=("\"${interfaces[i]}\""); done
  for i in "${!healthy[@]}"; do selection+=("$i : ${marks[${healthy[i]}]}"); done
  local IFS=,
  cat <<EOF
destroy table ip $table_name
table ip $table_name {
  set bypass {
    type ipv4_addr; flags interval; auto-merge;
    elements = { 0.0.0.0/8, 10.0.0.0/8, 100.64.0.0/10, 127.0.0.0/8,
                 169.254.0.0/16, 172.16.0.0/12, 192.168.0.0/16, 224.0.0.0/3 $local_routes }
  }
  chain ingress {
    type filter hook prerouting priority mangle; policy accept;
EOF
  for i in "${!interfaces[@]}"; do
    printf '    iifname "%s" meta mark 0 ct state new ct mark 0 fib daddr type local ct mark set %s\n' \
      "${interfaces[i]}" "${marks[i]}"
  done
  cat <<EOF
  }
  chain output {
    type route hook output priority mangle + 5; policy accept;
    meta mark != 0 return
    ct mark & $wan_bit != 0 meta mark set ct mark & $mask return
    oifname != { ${uplinks[*]} } return
    ip daddr @bypass return
    meta l4proto { tcp, udp } th dport 53 return
EOF
  if ((count > 0)); then
    printf '    ct state new ct direction original ct mark 0 counter ct mark set numgen inc mod %s map { %s }\n' \
      "$count" "${selection[*]}"
    printf '    ct mark & %s != 0 meta mark set ct mark & %s\n' "$wan_bit" "$mask"
  fi
  cat <<EOF
  }
  chain srcnat {
    type nat hook postrouting priority srcnat - 5; policy accept;
    ct direction reply return
    ip daddr @bypass return
EOF
  for i in "${!interfaces[@]}"; do
    printf '    oifname "%s" meta mark & %s == %s ct mark & %s == %s counter masquerade\n' \
      "${interfaces[i]}" "$mask" "${marks[i]}" "$mask" "${marks[i]}"
  done
  printf '  }\n}\n'
}

while true; do
  main_routes=$(ip -4 -j route show table main)
  devices=$(nmcli -t -f DEVICE,STATE device status) || devices=
  candidates=()
  for i in "${!interfaces[@]}"; do refresh_route "$i"; done

  if ((${#candidates[@]} && SECONDS >= next_dns_lookup)); then
    for i in "${!probe_hosts[@]}"; do
      if answer=$(timeout 2 getent ahostsv4 "${probe_hosts[i]}"); then
        read -r 'probe_addresses[i]' _ <<< "$answer"
      fi
    done
    if ((${#probe_addresses[@]})); then
      next_dns_lookup=$((SECONDS + 60))
    fi
  fi

  healthy=()
  pids=()
  for i in "${candidates[@]}"; do
    probe "$i" &
    pids[i]=$!
  done
  for i in "${candidates[@]}"; do
    if wait "${pids[i]}"; then healthy+=("$i"); fi
  done

  local_routes=$(jq -r '[.[].dst | select(. != "default")] | unique | map(", " + .) | join("")' <<< "$main_routes")
  rules=$(render_rules)
  if [[ $rules != "$last_rules" ]] || ! nft list table ip "$table_name" >/dev/null 2>&1; then
    nft -f - <<< "$rules"
    last_rules=$rules
  fi
  healthy_names=()
  for i in "${healthy[@]}"; do healthy_names+=("${interfaces[i]}"); done
  if [[ ${healthy_names[*]} != "$last_healthy" ]]; then
    last_healthy=${healthy_names[*]}
    printf 'Healthy IPv4 uplinks: %s\n' "${last_healthy:-none (using normal routing for new connections)}"
  fi
  sleep 5
done
