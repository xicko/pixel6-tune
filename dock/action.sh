#!/system/bin/sh
# magisk action button: state and the live charge window
ID=pixel6-dock
C=/sys/devices/platform/google,charger
B=/sys/class/power_supply/battery
[ -f /data/adb/modules/$ID/disable ] && echo "24/7 charger mode: OFF (charges to 100%)" || echo "24/7 charger mode: ON"
kill -0 "$(cat /dev/.pixel6-dock/pid 2>/dev/null)" 2>/dev/null && echo "watchdog: running" || echo "watchdog: NOT running (reboot to start it)"
tail -n 6 "${0%/*}/dock.log"
echo "--- now"
echo "charge window: $(cat $C/charge_start_level)-$(cat $C/charge_stop_level)%"
echo "battery: $(cat $B/capacity)% $(cat $B/status), $(( $(cat $B/current_now) / 1000 )) mA"
echo "charger input: $(cat /sys/class/power_supply/usb/online)"
