#!/system/bin/sh
# pixel 6 tune: battery-leaning cpu/gpu caps and a few low-overhead kernel settings.
# a watchdog keeps the caps in place, since the camera hal and thermal release reset them.
ID=pixel6-tune
STATE=/data/adb/modules/$ID
MODDIR=${0%/*}
CONF=/data/adb/$ID.conf
LOG=$MODDIR/tune.log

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
PRIME_MAX=2252000
MID_MAX=1999000
GPU_MAX=762000
SWAPPINESS=100
WATCH_SECS=60

if [ ! -f "$CONF" ]; then
  cat > "$CONF" <<'CFG'
# pixel 6 tune. reboot after editing, turn the module off in magisk for stock.
# x1 prime cores max (khz), stock 2802000
# steps: 2802000 2704000 2630000 2507000 2401000 2252000 2188000 2048000
PRIME_MAX=2252000
# a76 middle cores max (khz), stock 2253000
# steps: 2253000 2130000 1999000 1836000 1663000
MID_MAX=1999000
# gpu max (khz), stock 848000. steps: 848000 762000 701000 572000
GPU_MAX=762000
# zram swappiness, stock 60. higher keeps more apps in memory
SWAPPINESS=100
# watchdog interval (seconds)
WATCH_SECS=60
CFG
fi
. "$CONF"

PRIME=/sys/devices/system/cpu/cpufreq/policy6
MID=/sys/devices/system/cpu/cpufreq/policy4
GPU=/sys/devices/platform/1c500000.mali

# one watchdog per boot, whether magisk or the launcher started us
L=/dev/.$ID
if ! mkdir $L 2>/dev/null; then sleep 2; kill -0 "$(cat $L/pid 2>/dev/null)" 2>/dev/null && exit 0; fi
echo $$ > $L/pid
install_launcher

until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 2; done
sleep 30

: > "$LOG"
log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }
# only write when the value differs, and log it so system overrides show up. tabs read back as
# spaces, since printk reports its four values tab-separated
put() { [ -w "$1" ] || { log "FAIL $1 not writable"; return; }; cur=$(tr '\t' ' ' < "$1" 2>/dev/null); [ "$cur" = "$2" ] && return; echo "$2" > "$1" 2>/dev/null && log "set  $1 = $2 (was $cur)" || log "FAIL $1 = $2"; }
# caps only pull a limit down, a lower thermal limit is left alone
cap() { cur=$(cat "$1" 2>/dev/null); [ -n "$cur" ] && [ "$cur" -gt "$2" ] && put "$1" "$2"; }
# back to stock, but only if the limit is still ours
uncap() { [ "$(cat "$1" 2>/dev/null)" = "$2" ] && put "$1" "$3"; }

apply_once() {
  put /proc/sys/vm/swappiness "$SWAPPINESS"
  put /proc/sys/kernel/printk "3 4 1 3"
  for q in /sys/block/sd*/queue; do put "$q/iostats" 0; done
}
restore() {
  uncap $PRIME/scaling_max_freq "$PRIME_MAX" "$(cat $PRIME/cpuinfo_max_freq)"
  uncap $MID/scaling_max_freq "$MID_MAX" "$(cat $MID/cpuinfo_max_freq)"
  uncap $GPU/scaling_max_freq "$GPU_MAX" "$(cat $GPU/max_freq)"
  put /proc/sys/vm/swappiness 60
  put /proc/sys/kernel/printk "7 4 1 7"
  for q in /sys/block/sd*/queue; do put "$q/iostats" 1; done
}

log "started"
on=0
while true; do
  if [ -f "$STATE/remove" ]; then
    [ $on = 1 ] && restore
    log "module removed: back to stock, watchdog stopped"
    exit 0
  fi
  if [ -f "$STATE/disable" ]; then
    [ $on = 1 ] && { restore; log "turned off in Magisk: back to stock"; on=0; }
  else
    [ $on = 0 ] && { apply_once; log "on"; on=1; }
    cap $PRIME/scaling_max_freq "$PRIME_MAX"
    cap $MID/scaling_max_freq "$MID_MAX"
    cap $GPU/scaling_max_freq "$GPU_MAX"
  fi
  sleep "$WATCH_SECS"
done
