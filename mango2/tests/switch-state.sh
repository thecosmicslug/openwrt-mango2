#!/bin/sh
ROOT=$(cd "$(dirname "$0")/../.." && pwd) || exit 1
STATE=$ROOT/package/mango2/mango2-tools/files/usr/lib/mango2/switch-state.sh
T=$(mktemp -d) || exit 1
trap 'rm -rf "$T"' EXIT
FAIL=0

ok()   { echo "ok   $1"; }
fail() { echo "FAIL $1"; FAIL=1; }
is() {
	if [ "$1" = "$2" ]; then
		ok "$3"
	else
		fail "$3 (got '$1', want '$2')"
	fi
}
read_state() {
	MG1300_GPIO_DEBUG="$T/gpio" sh -c '. "$1"; mango2_switch_level' sh "$STATE"
}

cat > "$T/gpio" <<'GPIO'
gpiochip0: GPIOs 0-31, parent: platform/1e000600.gpio, 1e000600.gpio:
 gpio-16   (switch               |keys                 ) in  lo IRQ ACTIVE LOW
gpiochip1: GPIOs 32-63, parent: platform/1e000600.gpio, 1e000600.gpio:
 gpio-48   (reset                |keys                 ) in  hi IRQ ACTIVE LOW
GPIO
is "$(read_state)" lo "Linux 6.12 debugfs format"

cat > "$T/gpio" <<'GPIO'
 gpio-528  (                    |switch              ) in  lo IRQ ACTIVE LOW
GPIO
is "$(read_state)" lo "consumer label after separator and global GPIO offset"

cat > "$T/gpio" <<'GPIO'
gpio-16 (switch              ) in hi IRQ
GPIO
is "$(read_state)" hi "legacy debugfs format"

cat > "$T/gpio" <<'GPIO'
gpio-16   (switch               |keys                 ) in  ?   IRQ ACTIVE LOW
GPIO
if read_state >/dev/null 2>&1; then
	fail "unknown GPIO level is rejected"
else
	ok "unknown GPIO level is rejected"
fi

cat > "$T/gpio" <<'GPIO'
gpio-18   (reset                |keys                 ) in  hi IRQ ACTIVE LOW
GPIO
if read_state >/dev/null 2>&1; then
	fail "missing slide-switch line is rejected"
else
	ok "missing slide-switch line is rejected"
fi

exit "$FAIL"
