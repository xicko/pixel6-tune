#!/system/bin/sh
# pixel 6 dock: 24/7 charger mode. holds the battery in a window so the phone runs off the
# charger with the battery idle. turn it off in magisk to charge to 100% again.
ID=pixel6-dock
STATE=/data/adb/modules/$ID
MODDIR=${0%/*}
CONF=/data/adb/$ID.conf
LOG=$MODDIR/dock.log

# launcher in service.d, which magisk runs every boot even while the module is off
install_launcher() {
  f=/data/adb/service.d/$ID.sh
  mkdir -p /data/adb/service.d
  cat > $f <<EOS
#!/system/bin/sh
# started every boot for $ID, so it can be switched on live
[ -f $STATE/service.sh ] || { rm -f \$0; exit 0; }
exec sh $STATE/service.sh
EOS
  chmod 755 $f
}

# defaults, the config overrides them
CHARGE_STOP=60
CHARGE_START=55
WATCH_SECS=60

if [ ! -f "$CONF" ]; then
  cat > "$CONF" <<'CFG'
# pixel 6 dock. reboot after editing, turn the module off in magisk to charge normally.
# above CHARGE_STOP it cuts charger input and drains down to it, below CHARGE_START it charges
# back up. in between it runs off the charger. stock is 100 and 0 (no limit)
CHARGE_STOP=60
CHARGE_START=55
# watchdog interval (seconds)
WATCH_SECS=60
CFG
fi
. "$CONF"

C=/sys/devices/platform/google,charger

# one watchdog per boot, whether magisk or the launcher started us
L=/dev/.$ID
if ! mkdir $L 2>/dev/null; then sleep 2; kill -0 "$(cat $L/pid 2>/dev/null)" 2>/dev/null && exit 0; fi
echo $$ > $L/pid
install_launcher

until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
sleep 30

: > "$LOG"
log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }
put() { [ -w "$1" ] || { log "FAIL $1 not writable"; return; }; cur=$(cat "$1" 2>/dev/null); [ "$cur" = "$2" ] && return; echo "$2" > "$1" 2>/dev/null && log "set  $1 = $2 (was $cur)" || log "FAIL $1 = $2"; }

window() {
  # the driver rejects a stop level at or below the start level, so clear start first when needed
  [ "$(cat $C/charge_start_level)" -ge "$1" ] && put $C/charge_start_level 0
  put $C/charge_stop_level "$1"
  put $C/charge_start_level "$2"
}

log "started"
on=0
while true; do
  if [ -f "$STATE/remove" ]; then
    window 100 0
    log "module removed: charging back to stock, watchdog stopped"
    exit 0
  fi
  if [ -f "$STATE/disable" ]; then
    [ $on = 1 ] && { window 100 0; log "turned off in Magisk: charging back to stock (0-100%)"; on=0; }
  else
    [ $on = 0 ] && { log "on: holding ${CHARGE_START}-${CHARGE_STOP}%"; on=1; }
    window "$CHARGE_STOP" "$CHARGE_START"
  fi
  sleep "$WATCH_SECS"
done
