#!/system/bin/sh
# one-time settings, they stick without the module. run with: adb shell sh /data/local/tmp/settings.sh

# 0.5x animations, the ui feels about twice as quick
settings put global window_animation_scale 0.5
settings put global transition_animation_scale 0.5
settings put global animator_duration_scale 0.5

# stop background wi-fi/bluetooth scanning for location while those toggles are off
settings put global wifi_scan_always_enabled 0
settings put global ble_scan_always_enabled 0
