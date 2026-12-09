# AGENT.md — 手持弹幕工程指引

> 给 AI 协作者与贡献者的快速地图。本仓库已由 DevEco Studio 的 OpenHarmony Stage 模型模板演化为一个完整应用，不要再把它当作空模板处理。

## 项目定位

| 项目 | 内容 |
| --- | --- |
| 名称 | 手持弹幕 / Handheld Danmaku for HarmonyOS |
| 仓库 | `celynnmoonlight/handheld-danmaku-harmonyos` |
| 技术栈 | ArkTS、ArkUI 声明式 UI、Stage 模型、HarmonyOS 6.0.0(20) / API 20 |
| 应用标识 | `com.example.danmaku`，版本 `1.0.0`，`deviceTypes` 仅 `phone` |
| 核心行为 | 输入文字后自动横屏全屏，隐藏系统栏，大字无限循环滚动，点击或返回键退出并恢复窗口 |
| 底线 | 零网络请求、零权限、零数据收集、零三方运行时依赖 |

## 必读文件

| 文件 | 作用 |
| --- | --- |
| `entry/src/main/ets/pages/Index.ets` | 全部业务：编辑页、展示页、窗口切换、文字测量与滚动动画 |
| `entry/src/main/ets/entryability/EntryAbility.ets` | UIAbility 生命周期，`loadContent('pages/Index')` |
| `entry/src/main/resources/base/profile/main_pages.json` | 页面路由表 |
| `AppScope/app.json5` | 应用标识、版本、图标 |
| `AppScope/resources/base/element/string.json` | 显示名 `app_name`，当前为「手持弹幕」 |
| `build-profile.json5` | SDK 版本、产品与构建模式 |

`EntryBackupAbility.ets`、`hvigor` 配置、颜色与媒体资源通常无需阅读，除非改动备份行为、构建流程或图标。

## 不变量

1. `module.json5` 中 `module.type` 为 `entry`，`mainElement` 为 `EntryAbility`，skills 保留 `entity.system.home` 与 `ohos.want.action.home`。
2. `EntryAbility` 必须继承 `UIAbility`，`loadContent` 的路径与 `main_pages.json` 首项一致。
3. `entry/build-profile.json5` 的 `apiType` 保持 `stageMode`。
4. 目标 SDK 保持 `6.0.0(20)`，如调整需同步更新 README 与 CHANGELOG。
5. 保持零网络请求、零权限申请、零三方运行时依赖。

## 修改约定

1. ArkTS 类型写完整；窗口 API 调用保留异常捕获与明确提示，不要静默失败。
2. 中文注释解释领域规则、状态边界与安全约束，不逐行翻译代码。
3. 单个源文件不宜过长（约 300 行以内），逻辑变复杂时按职责拆到子目录。
4. 新增页面同步 `main_pages.json`，更换首页同步 `loadContent`。
5. 测量文字宽度的 `fontSize`、`fontWeight`、`letterSpacing` 必须与展示 `Text` 的渲染参数一致，否则动画时长会算错。
6. 不要写入本机绝对路径，不要改动 LICENSE 与 NOTICE 中的版权与许可声明。
7. 不提交签名证书、密钥、`local.properties`、`.idea`、`.hvigor`、`build`、`oh_modules`、`.DS_Store` 与构建产物。
8. 行为变更同步更新 README 与 CHANGELOG；发布相关变更同步更新 `docs/PUBLISHING.md`。

## 验证方式

交付前用 DevEco Studio 构建并在真机或模拟器上手工验证「输入 → 展示 → 退出 → 再次展示」完整链路，重点看窗口恢复与动画是否叠加。更细的验证清单见 `CONTRIBUTING.md`。

## 文档地图

README 面向使用者；`docs/IMPLEMENTATION.md` 讲实现原理；`docs/PUBLISHING.md` 讲发布清单；`CONTRIBUTING.md` 讲协作流程；`CHANGELOG.md` 单独记录版本变更；`SECURITY.md` 讲安全边界。
