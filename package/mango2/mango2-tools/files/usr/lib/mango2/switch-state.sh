#!/bin/sh

mango2_switch_level() {
	local gpio_file="${MG1300_GPIO_DEBUG:-/sys/kernel/debug/gpio}"

	[ -r "$gpio_file" ] || return 1
	awk '
		$1 ~ /^gpio-[0-9]+$/ &&
			($0 ~ /\([[:space:]]*switch[[:space:]]*[|)]/ ||
			 $0 ~ /\|[[:space:]]*switch[[:space:]]*\)/) {
			for (i = 1; i < NF; i++) {
				if ($i == "in" && ($(i + 1) == "hi" || $(i + 1) == "lo")) {
					print $(i + 1)
					found = 1
					exit
				}
			}
		}
		END { if (!found) exit 1 }
	' "$gpio_file"
}
