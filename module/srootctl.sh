#!/system/bin/sh
#
# Shell Root Off - APatch/KernelPatch helper
# Only changes the KernelPatch SU grant for UID 2000. Nothing else is modified.
#

PATH=/system/bin:/system/xbin:/data/adb/ap/bin:$PATH
TRUNCATE=/system/bin/truncate
LOG=/data/adb/shellrootoff.log

log() {
    printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S' 2>/dev/null)" "$*" >> "$LOG" 2>/dev/null
}

is_apatch() {
    [ -x /data/adb/apd ] && [ -f /data/adb/ap/version ] && [ -x "$TRUNCATE" ]
}

is_shell_granted() {
    "$TRUNCATE" su sumgr list 2>/dev/null | tr -d '\r' | grep -qx '2000'
}

off() {
    if ! is_apatch; then
        log "off: skip (not APatch/KernelPatch)"
        return 2
    fi
    if [ "$(id -u)" != "0" ]; then
        log "off: skip (uid is $(id -u), root required)"
        return 3
    fi
    if ! is_shell_granted; then
        log "off: uid 2000 already absent"
        return 0
    fi

    out=$("$TRUNCATE" su sumgr revoke 2000 2>&1)
    rc=$?
    if [ "$rc" = "0" ] && ! is_shell_granted; then
        log "off: revoked uid 2000 ($out)"
        return 0
    fi
    log "off: failed rc=$rc out=$out"
    return 1
}

on() {
    if ! is_apatch; then
        log "on: skip (not APatch/KernelPatch)"
        return 2
    fi
    if [ "$(id -u)" != "0" ]; then
        log "on: skip (uid is $(id -u), root required)"
        return 3
    fi
    if is_shell_granted; then
        log "on: uid 2000 already present"
        return 0
    fi

    out=$("$TRUNCATE" su sumgr grant 2000 0 u:r:magisk:s0 2>&1)
    rc=$?
    if [ "$rc" = "0" ] && is_shell_granted; then
        log "on: restored uid 2000 ($out)"
        return 0
    fi
    log "on: failed rc=$rc out=$out"
    return 1
}

status() {
    echo "== Shell Root Off =="
    if ! is_apatch; then
        echo "APatch/KernelPatch: not detected"
        return 2
    fi
    echo "APatch/KernelPatch: detected"
    if is_shell_granted; then
        echo "UID 2000 shell SU: PRESENT (can run su)"
    else
        echo "UID 2000 shell SU: ABSENT (cannot run su)"
    fi
    echo "SU uid list:"
    "$TRUNCATE" su sumgr list 2>&1 | sed 's/^/  /'
    echo "SSH listener:"
    (netstat -ltn 2>/dev/null | grep -E '(:22[[:space:]])' || echo "  port 22 not found") | sed 's/^/  /'
    echo "Log: $LOG"
    return 0
}

case "$1" in
    off)    off ;;
    on)     on ;;
    status) status ;;
    *)
        echo "Usage: $0 {off|on|status}" >&2
        exit 64
        ;;
esac
