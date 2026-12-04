#!/system/bin/sh
# the watchdog restores stock when it sees the module marked for removal, this just cleans up
rm -f /data/adb/pixel6-tune.conf
rm -f /data/adb/service.d/pixel6-tune.sh
