#!/system/bin/sh
MODDIR=${0%/*}

# Keep a small boot-time record. Do not let logging failures block boot.
: > /data/adb/shellrootoff.log 2>/dev/null
printf '%s boot: post-fs-data\n' "$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null)" >> /data/adb/shellrootoff.log 2>/dev/null

"$MODDIR/srootctl.sh" off
exit 0
