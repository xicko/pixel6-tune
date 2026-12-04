# install the boot launcher now too, so a module turned off before its first reboot still starts
mkdir -p /data/adb/service.d
cat > /data/adb/service.d/pixel6-dock.sh <<'EOS'
#!/system/bin/sh
# started every boot for pixel6-dock, so it can be switched on live
[ -f /data/adb/modules/pixel6-dock/service.sh ] || { rm -f $0; exit 0; }
exec sh /data/adb/modules/pixel6-dock/service.sh
EOS
chmod 755 /data/adb/service.d/pixel6-dock.sh
