#!/system/bin/sh
# compile every user app ahead of time with the speed filter. sideloaded apps install as verify
# and stay on the jit until the idle job gets to them.
# run as root, detached so a dropped adb session doesn't kill it:
#   su -c 'nohup sh /data/local/tmp/compile-apps.sh >/dev/null 2>&1 &'
# progress in /data/local/tmp/compile_all.progress, result in /data/local/tmp/compile_all.log
LOG=/data/local/tmp/compile_all.log
: > $LOG
echo "start $(date) free=$(df -h /data | tail -1 | awk '{print $4}')" >> $LOG
pkgs=$(pm list packages -3 | sed 's/package://')
n=0; ok=0; fail=0; total=$(echo "$pkgs" | wc -l)
for p in $pkgs; do
  n=$((n+1))
  r=$(cmd package compile -m speed -f "$p" 2>&1 | tail -1)
  case "$r" in Success*) ok=$((ok+1));; *) fail=$((fail+1)); echo "FAIL $p: $r" >> $LOG;; esac
  echo "$n/$total ok=$ok fail=$fail $p" > /data/local/tmp/compile_all.progress
done
echo "done $(date) ok=$ok fail=$fail free=$(df -h /data | tail -1 | awk '{print $4}')" >> $LOG
