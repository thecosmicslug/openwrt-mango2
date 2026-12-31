mango2_find_led() {
	local suffix="$1" path name

	for path in /sys/class/leds/*; do
		[ -e "$path/trigger" ] || continue
		name="${path##*/}"
		case "$name" in
			"$suffix"|*:"$suffix")
				printf '%s\n' "$path"
				return 0
				;;
		esac
	done

	return 1
}

mango2_set_led() {
	local suffix="$1" trigger="$2" brightness="$3" delay="${4:-500}" led

	led="$(mango2_find_led "$suffix")" || {
		logger -t switch-mode "LED $suffix not found"
		return 0
	}

	printf '%s\n' "$trigger" > "$led/trigger" || {
		logger -t switch-mode "could not set trigger for LED $suffix"
		return 0
	}

	if [ "$trigger" = timer ]; then
		printf '%s\n' "$delay" > "$led/delay_on" ||
			logger -t switch-mode "could not set LED $suffix delay_on"
		printf '%s\n' "$delay" > "$led/delay_off" ||
			logger -t switch-mode "could not set LED $suffix delay_off"
	fi

	printf '%s\n' "$brightness" > "$led/brightness" ||
		logger -t switch-mode "could not set brightness for LED $suffix"
}

mango2_set_normal_leds() {
	mango2_set_led white:system none 0
	mango2_set_led blue:run none 255
}
