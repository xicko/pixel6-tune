# install the boot launcher now too, so a module turned off before its first reboot still starts
mkdir -p /data/adb/service.d
cat > /data/adb/service.d/pixel6-tune.sh <<'EOS'
#!/system/bin/sh
# started every boot for pixel6-tune, so it can be switched on live
[ -f /data/adb/modules/pixel6-tune/service.sh ] || { rm -f $0; exit 0; }
exec sh /data/adb/modules/pixel6-tune/service.sh
EOS
chmod 755 /data/adb/service.d/pixel6-tune.sh
