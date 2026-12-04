#!/system/bin/sh
# magisk action button: state, recent watchdog log and live values
ID=pixel6-tune
[ -f /data/adb/modules/$ID/disable ] && echo "Pixel 6 Tune: OFF (stock clocks)" || echo "Pixel 6 Tune: ON"
kill -0 "$(cat /dev/.pixel6-tune/pid 2>/dev/null)" 2>/dev/null && echo "watchdog: running" || echo "watchdog: NOT running (reboot to start it)"
tail -n 12 "${0%/*}/tune.log"
echo "--- now"
echo "prime max: $(cat /sys/devices/system/cpu/cpufreq/policy6/scaling_max_freq)"
echo "mid max:   $(cat /sys/devices/system/cpu/cpufreq/policy4/scaling_max_freq)"
echo "gpu max:   $(cat /sys/devices/platform/1c500000.mali/scaling_max_freq)"
echo "swappiness: $(cat /proc/sys/vm/swappiness)"
