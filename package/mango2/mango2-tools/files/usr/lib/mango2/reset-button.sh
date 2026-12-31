#!/bin/sh

. /lib/functions.sh
. /usr/lib/mango2/switch-leds.sh

OVERLAY="$(grep ' /overlay ' /proc/mounts)"

confirm_mode_and_restore() {
	local new_mode="$1"

	(
		if [ "$new_mode" = wifi ]; then
			mango2_set_led blue:run none 0
			mango2_set_led white:system none 255
		else
			mango2_set_led white:system none 0
			mango2_set_led blue:run timer 255 120
		fi

		sleep 2
		if ! ACTION=sync /etc/rc.button/BTN_0; then
			logger -t switch-mode "could not restore switch state after mode confirmation"
		fi
	) &
}

switch_mode() {
	local current_mode new_mode tmp_file

	if [ -r /etc/switch_mode ]; then
		current_mode="$(cat /etc/switch_mode)" || {
			logger -t switch-mode "could not read /etc/switch_mode"
			return 1
		}
	else
		current_mode=wifi
	fi

	case "$current_mode" in
		vpn) new_mode=wifi ;;
		wifi) new_mode=vpn ;;
		*)
			logger -t switch-mode "unknown mode '$current_mode' in /etc/switch_mode"
			return 1
			;;
	esac

	tmp_file="/etc/switch_mode.$$"
	printf '%s\n' "$new_mode" > "$tmp_file" || {
		logger -t switch-mode "could not write new switch mode"
		return 1
	}
	mv "$tmp_file" /etc/switch_mode || {
		rm -f "$tmp_file"
		logger -t switch-mode "could not install new switch mode"
		return 1
	}

	logger -t switch-mode "RESET button (${SEEN}s): switched mode $current_mode -> $new_mode"
	if ! ACTION=sync /etc/rc.button/BTN_0; then
		logger -t switch-mode "mode changed to $new_mode but the slide-switch state could not be applied"
	fi
	confirm_mode_and_restore "$new_mode"
}

case "$ACTION" in
	pressed)
		[ -z "$OVERLAY" ] && return 0
		return 5
		;;
	timeout)
		. /etc/diag.sh
		set_state failsafe
		;;
	released)
		seen="${SEEN:-0}"
		case "$seen" in
			''|*[!0-9]*)
				logger -t switch-mode "invalid reset-button hold duration '$seen'"
				return 1
				;;
		esac

		if [ "$seen" -lt 5 ]; then
			switch_mode || return 1
		elif [ "$seen" -ge 5 ] && [ -n "$OVERLAY" ]; then
			logger -t switch-mode "RESET button (${seen}s): triggering factory reset"
			echo "FACTORY RESET" > /dev/console
			factoryreset -y && reboot &
		fi
		;;
esac

return 0
