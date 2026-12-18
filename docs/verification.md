# Device verification

Date: 2026-12-18  
Device: OnePlus PLU110, Android 16, user build  
Root: APatch 11224 (KernelPatch)  
SSH: KernelSU SSH (ksu-ssh) v0.30

## Baseline before installing the module

- `su -v` → `11224:APatch`
- `truncate su sumgr list` included UID `2000`
- `truncate su sumgr profile 2000` →
  `uid: 2000, to_uid: 0, scontext: u:r:magisk:s0`
- `su 2000 -c '/system/bin/su -c id'` succeeded and returned uid 0
- `adb shell` was uid 0 because Sui ADB Root had injected a root `adbd`
- `sshd` was running and TCP 22 was listening

## After installing the module (before reboot)

The module was installed with APatch's official CLI:

```sh
/data/adb/apd module install /data/local/tmp/shellrootoff_v1.0.zip
```

The staged `service.sh` was run once to validate the current boot:

- UID `2000` disappeared from `truncate su sumgr list`
- `su 2000 -c '/system/bin/su -c id'` failed with exit code 127
- a granted app UID (10042) still ran `su` successfully as root
- UID 0 and its SU were still usable
- `sshd` and port 22 stayed available
- Sui `sui_supervisor` and `sui_shell` stayed running

## After a real reboot

`adb reboot` was executed and the device was allowed to reach
`sys.boot_completed=1`:

- The boot ID changed.
- The module moved from `modules_update` to `/data/adb/modules/shellrootoff`
  and was enabled.
- `/data/adb/shellrootoff.log` recorded the post-fs-data revocation.
- UID `2000` was absent from `truncate su sumgr list`.
- `su 2000 -c '/system/bin/su -c id'` failed with exit code 127.
- A granted app UID (10042) still succeeded with `su`; UID 0 still succeeded.
- A real SSH login as the `shell` account was performed with a temporary
  public key. The session reported `uid=2000(shell)`; inside the session,
  `/system/bin/su -c id` failed with exit code 127. The temporary key was
  removed and `authorized_keys` was restored to its original checksum.
- `sshd` was running and TCP 22 was listening on IPv4 and IPv6.
- Sui ADB Root became active after the boot completed, so `adb shell` was
  uid 0 again. This is Sui's official ADB Root feature and is intentionally
  not changed by this module.

## Integrity checks

The following files had the same SHA-256 before and after the test:

- `/data/adb/ap/package_config`
- `/data/adb/ap/su_path`
- `/data/adb/sui/enable_adb_root`
- `/data/adb/sui/enable_adb_root_injection`
- `/data/ssh/sshd_config`
- `/data/adb/modules/ksu-ssh/module.prop`
- `/data/adb/modules/zygisk-sui/module.prop`

## Rollback check

- Running `uninstall.sh` restored UID 2000 to
  `uid: 2000, to_uid: 0, scontext: u:r:magisk:s0`.
- Running `service.sh` again removed UID 2000 from the SU list.

## Current artifact

`dist/shellrootoff_v1.0.zip`

- Size: 4216 bytes
- SHA-256: `00f7d0f02a9ee1a800231035bdf9f180435223058c4c6a890450ec12b4037ba0`
