# Changelog

## v1.0 - 2026-12-18

- 首个公开版本。
- 开机在 `post-fs-data` 和 `service` 阶段撤销 APatch/KernelPatch 对 UID 2000 的 SU 授权。
- 在 `sys.boot_completed=1` 后再次确认。
- 卸载时恢复 UID 2000 的默认 SU 授权。
- 提供 `action.sh` 手动重新应用并查看状态。
- 不修改 Sui、SSH、adbd、ADB Root 或 `package_config`。
