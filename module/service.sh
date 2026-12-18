#!/system/bin/sh
MODDIR=${0%/*}
CTL="$MODDIR/srootctl.sh"

# First pass: apply as early as the late_start service stage allows.
"$CTL" off

# Second pass after Android reports boot completion. This covers any component
# that might still be finishing setup and keeps the state correct for SSH use.
i=0
while [ "$(getprop sys.boot_completed 2>/dev/null)" != "1" ] && [ "$i" -lt 120 ]; do
    sleep 1
    i=$((i + 1))
done
"$CTL" off
exit 0
