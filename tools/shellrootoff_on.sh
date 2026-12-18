#!/system/bin/sh
# Restore the APatch/KernelPatch default: allow SU for Android shell (UID 2000).
# Run as root, for example from APatch Manager's root shell:
#   sh /data/local/tmp/shellrootoff_on.sh

if [ "$(id -u)" != "0" ]; then
    echo "root required" >&2
    exit 1
fi

/system/bin/truncate su sumgr grant 2000 0 u:r:magisk:s0
/system/bin/truncate su sumgr profile 2000
/system/bin/truncate su sumgr list
