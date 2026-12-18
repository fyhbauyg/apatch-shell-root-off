# Shell Root Off (APatch) v1.0

## 作用

APatch 使用的 KernelPatch 在开机时默认给 Android `shell`（UID 2000）授予 SU
权限，因此 KernelSU SSH 以 `shell` 账户登录后可以无提示执行 `/system/bin/su` 变成
root。APatch 的 `package_config` 保存的是应用授权；`apd` 的刷新逻辑会刻意跳过
UID 0 和 2000，不撤销它们。

本模块在 APatch 的 `post-fs-data` 和 `service`（以及 `sys.boot_completed=1`
之后）阶段执行：

```sh
/system/bin/truncate su sumgr revoke 2000
```

这是 KernelPatch 官方 Super 命令中的 SU 权限管理接口，只撤销 UID 2000 的 SU
授权，不修改 `/data/adb/ap/package_config`、`/data/adb/sui`、SSH 配置或 adbd。

## 不影响什么

- KernelSU SSH 的 sshd 仍以 root 启动，端口 22 和认证配置不变；`shell` 账户仍可
  登录并执行普通 shell 命令，只是不能再用 `su` 提权。
- Sui/Shizuku 的守护进程、root 端 Binder、`sui_shell` 以及各 App 的 Sui 授权
  不受影响；各 App 在 APatch 中的 SU 授权也保持不变。
- UID 0（root）和已授权 App 的 SU 权限保持不变。
- 不修改 ADB Root。当前如果 Sui 的 **ADB Root** 处于开启状态，`adb shell`
  仍会直接是 uid 0；要关闭它，请用 Sui 管理界面右上角菜单的 **ADB Root**
  选项（官方设置，可随时改回）。本模块不碰这个开关，以免影响 Sui 工作。

## 安装

在 APatch 管理器中像普通模块一样安装 `shellrootoff_v1.0.zip`，然后重启。也可以用：

```sh
su -c '/data/adb/apd module install /data/local/tmp/shellrootoff_v1.0.zip'
```

APatch 会把模块放入 `modules_update`，重启后生效。

## 查看状态

```sh
su -c '/data/adb/modules/shellrootoff/action.sh'
su -c 'truncate su sumgr list'
su -c 'cat /data/adb/shellrootoff.log'
```

## 临时恢复 shell 的 SU

不卸载模块，仅当前开机恢复：

```sh
su -c 'truncate su sumgr grant 2000 0 u:r:magisk:s0'
```

或在 APatch 管理器的超级用户页面重新给 Shell 授权。重启后模块会再次撤销。

## 卸载 / 回滚

在 APatch 管理器中卸载本模块并重启。模块的 `uninstall.sh` 会在卸载时执行
`truncate su sumgr grant 2000 0 u:r:magisk:s0`，把 UID 2000 的 SU 恢复为
KernelPatch 默认状态。

如果不方便重启，也可以先执行上面的 `grant` 命令立即恢复。

## 日志

`/data/adb/shellrootoff.log`
