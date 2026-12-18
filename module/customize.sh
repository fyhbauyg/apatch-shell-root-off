#!/system/bin/sh

ui_print "- Shell Root Off v1.0"
ui_print "- APatch/KernelPatch only: revoke SU from UID 2000 (shell)"
ui_print "- Leaves SSH, Sui/Shizuku app grants and package_config untouched"

chmod 0755 "$MODPATH/srootctl.sh" "$MODPATH/post-fs-data.sh" "$MODPATH/service.sh" "$MODPATH/action.sh" "$MODPATH/uninstall.sh"
chmod 0644 "$MODPATH/module.prop" "$MODPATH/README.md"
