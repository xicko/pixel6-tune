#!/system/bin/sh
rm -f /data/adb/pixel6-dock.conf
# hand charging back to stock
echo 0 > /sys/devices/platform/google,charger/charge_start_level
echo 100 > /sys/devices/platform/google,charger/charge_stop_level
rm -f /data/adb/service.d/pixel6-dock.sh
