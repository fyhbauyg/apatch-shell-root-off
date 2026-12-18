#!/system/bin/sh
MODDIR=${0%/*}

# Restore the APatch/KernelPatch default (shell UID 2000 has SU) immediately.
"$MODDIR/srootctl.sh" on
rm -f /data/adb/shellrootoff.log 2>/dev/null
exit 0
