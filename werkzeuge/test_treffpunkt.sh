#!/bin/sh
# Zwei Spiele hinter zwei getrennten Routern (nachgebaut mit Linux-Netzen, braucht root, ip und iptables).
# RANDOM_A=1 oder RANDOM_B=1: dieser Router vergibt fuer jedes Ziel einen anderen Port (schwierigster Fall)
cd "$(dirname "$0")/.." || exit 1
O=$(mktemp -d); for x in netz ra rb a b; do ip netns add t_$x; ip -n t_$x link set lo up; done
kabel() { ip link add "$2" netns "$1" type veth peer name "$5" netns "$4"; ip -n "$1" addr add "$3" dev "$2"; ip -n "$4" addr add "$6" dev "$5"; ip -n "$1" link set "$2" up; ip -n "$4" link set "$5" up; }
kabel t_netz n1 80.1.1.1/24 t_ra wan0 80.1.1.2/24; kabel t_netz n2 80.2.2.1/24 t_rb wan0 80.2.2.2/24
kabel t_ra lan0 192.168.178.1/24 t_a eth0 192.168.178.20/24; kabel t_rb lan0 192.168.178.1/24 t_b eth0 192.168.178.20/24
ip netns exec t_netz sysctl -qw net.ipv4.ip_forward=1
ip -n t_ra route add default via 80.1.1.1; ip -n t_rb route add default via 80.2.2.1
router() { ip netns exec $1 sysctl -qw net.ipv4.ip_forward=1; ip -n $2 route add default via 192.168.178.1
  ip netns exec $1 iptables -t nat -A POSTROUTING -o wan0 -j MASQUERADE $3
  ip netns exec $1 iptables -A FORWARD -i wan0 -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT; ip netns exec $1 iptables -A FORWARD -i wan0 -j DROP; ip netns exec $1 iptables -A INPUT -i wan0 -j DROP; }
router t_ra t_a ${RANDOM_A:+--random}; router t_rb t_b ${RANDOM_B:+--random}
ip netns exec t_netz python3 werkzeuge/treffpunkt_nachbau.py 80.1.1.1 8099 3478 & S=$!
sleep 1; export SPIEL_TEST=1 SPIEL_TREFF=http://80.1.1.1:8099 SPIEL_STUN=80.1.1.1:3478 CODE_DATEI=$O/code.txt
ROLLE=gast XDG_DATA_HOME=$O/b timeout 200 ip netns exec t_b godot --headless --path . -s werkzeuge/test_treffpunkt.gd > $O/b.txt 2>&1 & G=$!
ROLLE=host XDG_DATA_HOME=$O/a timeout 200 ip netns exec t_a godot --headless --path . -s werkzeuge/test_treffpunkt.gd > $O/a.txt 2>&1; E=$?
wait $G; F=$?; kill $S; grep -hE "^OK|FEHLER|SCRIPT|Meldung|aussen|Ergebnis|at: .*res" $O/a.txt $O/b.txt
for x in netz ra rb a b; do ip netns del t_$x; done
[ $E -eq 0 ] && [ $F -eq 0 ]
