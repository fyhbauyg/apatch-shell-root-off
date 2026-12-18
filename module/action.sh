#!/system/bin/sh
MODDIR=${0%/*}

# Idempotent manual action: re-apply the restriction and print current status.
"$MODDIR/srootctl.sh" off
"$MODDIR/srootctl.sh" status
