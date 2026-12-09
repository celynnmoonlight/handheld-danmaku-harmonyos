# 发布前清单

工程目前保留 DevEco Studio 模板默认值，仅供本地开发与开源演示。正式签名或上架前需要逐项替换。

| 事项 | 位置 | 建议 |
| --- | --- | --- |
| 应用标识 | `AppScope/app.json5` 的 `bundleName` | 把 `com.example.danmaku` 换成自有反向域名标识，一经发布不应再改 |
| 厂商信息 | `AppScope/app.json5` 的 `vendor` | 把 `example` 换成实际主体名称 |
| 签名配置 | `build-profile.json5` 的 `signingConfigs` | 当前为空数组，只能产出未签名 HAP；按 DevEco Studio 流程生成并关联自己的证书 |
| 应用图标 | `AppScope/resources` 与 `entry/src/main/resources/base/media` | 替换分层图标、前景、背景与启动图，避免沿用模板图形 |
| 版本号 | `AppScope/app.json5` 的 `versionCode` / `versionName` | 与 `CHANGELOG.md` 同步递增 |
| 模块描述 | `entry/src/main/resources/base/element/string.json` | 已填入中文描述，发布时按实际主体调整 |
| 设备范围 | `entry/src/main/module.json5` 的 `deviceTypes` | 当前仅 `phone`；适配平板后再追加并在真机验证 |
| 隐私说明 | 应用市场资料 | 本项目不申请权限、不联网、不采集数据，按平台要求如实声明 |

## 签名材料处理

1. 在 DevEco Studio 中生成或导入证书与 Profile，让 IDE 写入本地签名配置。
2. 签名文件只保存在本机，不要复制进仓库目录。
3. 若确需把证书放在工程附近，先确认 `.gitignore` 已覆盖对应后缀，再用 `git status` 复核。
4. `local.properties`、`.env`、包含账号或 token 的配置一律留在本机。

## 不要提交

证书与密钥、签名 Profile、`local.properties`、`.idea`、`.hvigor`、`build`、`oh_modules`、`.DS_Store`、HAP 产物与构建日志。完整忽略规则见根目录 `.gitignore`，安全边界见 [安全政策](../SECURITY.md)。

发布相关的改动请同步更新本文件与 `CHANGELOG.md`。
