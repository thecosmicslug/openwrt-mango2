#!/bin/sh

ROOT=$(cd "$(dirname "$0")/../.." && pwd) || exit 1
SCRIPT=$ROOT/package/mango2/mango2-tools/files/etc/uci-defaults/98_mango2-lan-ipv6
T=$(mktemp -d) || exit 1
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"
DB=$T/uci
FAIL=0

ok() {
	echo "ok   $1"
}

fail() {
	echo "FAIL $1"
	FAIL=1
}

cat > "$T/bin/uci" <<'MOCK'
#!/bin/sh
[ "$1" = -q ] && shift
command=$1
shift

case "$command" in
	get)
		key=$1
		while IFS= read -r line; do
			case "$line" in
				"$key"=*) printf '%s\n' "${line#*=}"; exit 0 ;;
			esac
		done < "$MOCK_UCI_DB"
		exit 1
		;;
	set)
		key=${1%%=*}
		value=${1#*=}
		tmp="$MOCK_UCI_DB.tmp"
		while IFS= read -r line; do
			case "$line" in
				"$key"=*) continue ;;
			esac
			printf '%s\n' "$line"
		done < "$MOCK_UCI_DB" > "$tmp"
		printf '%s=%s\n' "$key" "$value" >> "$tmp"
		mv "$tmp" "$MOCK_UCI_DB"
		;;
	delete)
		key=$1
		tmp="$MOCK_UCI_DB.tmp"
		while IFS= read -r line; do
			case "$line" in
				"$key"=*) continue ;;
			esac
			printf '%s\n' "$line"
		done < "$MOCK_UCI_DB" > "$tmp"
		mv "$tmp" "$MOCK_UCI_DB"
		;;
	commit)
		;;
	*)
		exit 2
		;;
esac
MOCK
chmod +x "$T/bin/uci"

cat > "$DB" <<'CONFIG'
network.lan.ipv6=1
network.lan.delegate=1
network.lan.ip6assign=60
network.lan.ip6class=wan
network.lan.ip6hint=2
network.lan.ip6ifaceid=eui64
network.lan.ip6addr=2001:db8::1
network.lan.ip6gw=2001:db8::2
network.lan.ip6prefix=2001:db8::/64
network.wan.ipv6=1
dhcp.lan.dhcpv6=server
dhcp.lan.ra=server
dhcp.lan.ndp=hybrid
CONFIG

run_defaults() {
	PATH="$T/bin:$PATH" MOCK_UCI_DB="$DB" sh "$SCRIPT"
}

get() {
	MOCK_UCI_DB="$DB" "$T/bin/uci" -q get "$1"
}

expect() {
	actual="$(get "$1")"
	if [ "$actual" = "$2" ]; then
		ok "$1=$2"
	else
		fail "$1: expected $2, got ${actual:-<unset>}"
	fi
}

expect_absent() {
	if get "$1" >/dev/null 2>&1; then
		fail "$1 should be absent"
	else
		ok "$1 removed"
	fi
}

run_defaults || fail "defaults script failed"
expect network.lan.ipv6 0
expect network.lan.delegate 0
for option in ip6assign ip6class ip6hint ip6ifaceid ip6addr ip6gw ip6prefix; do
	expect_absent "network.lan.$option"
done
expect dhcp.lan.dhcpv6 disabled
expect dhcp.lan.ra disabled
expect dhcp.lan.ndp disabled
expect network.wan.ipv6 1
expect system.@system[0].mango2_lan_ipv6_defaults 1

MOCK_UCI_DB="$DB" "$T/bin/uci" set network.lan.ipv6=1
MOCK_UCI_DB="$DB" "$T/bin/uci" set dhcp.lan.ra=server
run_defaults || fail "second defaults run failed"
expect network.lan.ipv6 1
expect dhcp.lan.ra server

exit "$FAIL"
