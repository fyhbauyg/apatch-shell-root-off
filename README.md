# APatch Shell Root Off

一个面向 **APatch / KernelPatch** 的开机模块：每次启动时撤销 Android `shell`
（UID 2000）的 SU 权限，避免 KernelSU SSH 以 `shell` 账户登录后再通过 `su`
直接变成 root。

> 本项目与 APatch、KernelPatch、KernelSU 或 Sui 官方无关，是独立的小工具。

## 为什么需要它

APatch 使用的 KernelPatch 在开机时默认把 UID 0 和 UID 2000 放进 SU 允许列表。
APatch 的 `package_config` 保存的是应用授权，`apd` 在刷新授权时还会明确跳过
UID 0 和 2000：

```rust
if *uid == 0 || *uid == 2000 {
    warn!("[refresh_ap_package_list] Skip revoking critical uid: {}", uid);
    continue;
}
```

因此每次重启后，`shell` 又会拥有无提示执行 `su` 的能力。APatch 超级用户页面
可以手动撤销 Shell（对应 KernelPatch 的 `sumgr revoke 2000`），但目前没有找到
官方的“每次开机自动撤销”的持久配置。

本模块在 APatch 的 `post-fs-data` 和 `service` 阶段执行官方接口：

```sh
/system/bin/truncate su sumgr revoke 2000
```

并在 `sys.boot_completed=1` 之后再次确认。卸载模块时会执行
`sumgr grant 2000 0 u:r:magisk:s0`，恢复 KernelPatch 默认行为。

## 不做什么

- 不修改 `/data/adb/ap/package_config`、`/data/adb/ap/su_path`。
- 不修改 `/data/adb/sui` 下的任何文件，不影响 Sui/Shizuku 给指定 App 的授权。
- 不修改 `/data/ssh` 或 KernelSU SSH 模块的配置；`sshd` 继续正常运行。
- 不修改 adbd，也不关闭 Sui 的 ADB Root。
- 不撤销 UID 0 或已授权 App 的 SU 权限。

## 当前 ADB root 的另一条链路

如果 `adb shell` 直接就是 `uid=0`，那通常不是 APatch 给的，而是 Sui 的
**ADB Root** 功能：`adbd` 以 `--root_seclabel=u:r:su:s0` 运行，`/data/adb/sui`
下会出现 `enable_adb_root` 等标记。

要关闭它，请使用 Sui 官方入口：打开 Sui 管理界面 → 右上角菜单 → **ADB Root** →
选择 **Off**（或需要时选 **Enable for next boot once**）。这是 Sui 的官方设置，
随时可以改回；本模块不碰它，以免影响 Sui/Shizuku 和 ADB 调试。

## 兼容性

- 支持：APatch / KernelPatch（需要 `/data/adb/apd` 和 `/system/bin/truncate`）。
- 在 Magisk 或 KernelSU 上安装会安全跳过，不产生副作用，但也不会提供 shell
  限制；它们使用不同的 SU 机制。
- 需要 root 权限执行模块脚本；模块在 APatch 的模块环境中运行。

## 安装

推荐在 [Releases](https://github.com/fyhbauyg/apatch-shell-root-off/releases/latest) 下载 `shellrootoff_v1.0.zip`，然后在
APatch 管理器的“模块”页面安装并重启。

也可以在 root shell 中执行：

```sh
su -c '/data/adb/apd module install /data/local/tmp/shellrootoff_v1.0.zip'
su -c 'reboot'
```

APatch 会先把模块放入 `modules_update`，重启后正式生效。

## 验证

```sh
# 当前 shell 的 SU 列表（UID 2000 应消失）
su -c 'truncate su sumgr list'

# 模块状态与日志
su -c '/data/adb/modules/shellrootoff/action.sh'
su -c 'cat /data/adb/shellrootoff.log'

# 模拟 uid=2000 的 shell 再次 su，预期失败
su 2000 -c '/system/bin/su -c id'
```

完整的真机验证记录见 [docs/verification.md](docs/verification.md)。

## 恢复与卸载

不卸载、仅当前开机恢复 UID 2000 的 SU：

```sh
su -c 'truncate su sumgr grant 2000 0 u:r:magisk:s0'
```

也可以运行仓库中的 [tools/shellrootoff_on.sh](tools/shellrootoff_on.sh)，或在
APatch 超级用户页面重新给 Shell 授权。重启后模块会再次关闭。

卸载（APatch 管理器卸载，或命令行）：

```sh
su -c '/data/adb/apd module uninstall shellrootoff'
su -c 'reboot'
```

模块的 `uninstall.sh` 会在卸载时恢复 UID 2000 的默认 SU 授权。直接禁用模块并
重启也会回到 KernelPatch 的默认行为。

## 安全边界

- 本模块只关闭 **APatch/KernelPatch 的 `su` 通道**，不改变 SSH 的 root 账户。
  如果 `/data/ssh/sshd_config` 允许 `PermitRootLogin yes`，或者 `root` 的
  `authorized_keys` 仍可登录，那么以 `root` 账户登录仍然是 root。需要隔离时，
  请仅使用 `shell` 账户并收紧 root 登录/密钥。
- Sui 的 App 授权是独立通道。如果 Sui 给 `com.android.shell` 或 SSH 用户可访问
  的 App 授予了 root，仍可经 Sui 获得高权限；请保持 Sui 授权最小化。
- 不要通过删除 `/data/adb/sui` 内的标记文件来关闭 ADB Root；请使用 Sui 界面。
- 测试过 OnePlus PLU110 / Android 16 / APatch 11224；其他设备/版本请先在可回滚
  环境验证。

## 构建

模块源码在 `module/`，构建脚本：

```sh
./build.sh
```

需要 `zip`。生成的 zip 位于 `dist/shellrootoff_v1.0.zip`，模块内容位于 zip 根目录。

## 参考

- APatch FAQ: <https://apatch.dev/faq.html>
- APatch 授权刷新源码: <https://github.com/bmax121/APatch/blob/main/apd/src/supercall.rs>
- KernelPatch Super 命令（`sumgr`）: <https://github.com/bmax121/KernelPatch/blob/main/doc/zh-CN/super-command.md>
- Sui ADB Root 说明: <https://github.com/XiaoTong6666/Sui>

## License

MIT
