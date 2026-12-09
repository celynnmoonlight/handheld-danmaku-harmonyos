# 手持弹幕 (Handheld Danmaku for HarmonyOS)

> 输入一句话，手机立刻变成一块会滚动的弹幕牌。

[![Platform](https://img.shields.io/badge/HarmonyOS-API%2020-FF4B2B)](https://developer.harmonyos.com/)
[![Language](https://img.shields.io/badge/ArkTS-Stage%20Model-3B82F6)](https://developer.harmonyos.com/)
[![License](https://img.shields.io/badge/License-Apache%202.0-55D98A)](LICENSE)

**手持弹幕**是一个运行在 HarmonyOS 手机上的单页应用：写一句话，点击发送，应用自动切换横屏并隐藏系统栏，把文字以大号发光黄字从右向左无限循环滚动展示；点击屏幕或按返回键即可回到编辑页。

演唱会与应援现场、接机接站、活动现场引导、直播间举牌、课堂点名、门店叫号，凡是「需要让远处的人看清一句话」的场合都能用。

## 特性

| 特性 | 说明 |
| --- | --- |
| 一键沉浸展示 | 自动切换横屏、铺满全屏并隐藏状态栏与导航栏，展示时没有任何界面干扰 |
| 恒定速度滚动 | 实测文字宽度后按「屏幕宽 + 文本宽」计算时长，长短文字都以约 150 vp/s 的同一线速度通过屏幕 |
| 无限循环 | 线性动画无限重复，无需手动重启定时器 |
| 切换不叠加 | 动画令牌机制保证横竖屏切换、反复进出展示时不会残留多条动画 |
| 安全退出 | 点击屏幕或按返回键退出，自动恢复系统栏并回到竖屏 |
| 纯本地 | 不联网、不申请权限、不读写外部存储、不采集数据、无三方运行时依赖 |

## 预览

仓库暂未附带截图，两个界面的实际表现如下，欢迎在真机上截图后通过 PR 补充。

| 界面 | 表现 |
| --- | --- |
| 编辑页 | 深色背景与模糊光晕，`LIVE` 标签、标题「让想说的话 / 被看见。」、输入框与发送按钮，页面底部标注 API 20、本地运行、无需网络等信息 |
| 展示页 | 纯黑背景，单行亮黄粗体大字带发光阴影，从右侧进入、左侧移出并循环，容器裁剪溢出，点击任意位置退出 |

## 环境要求

| 项目 | 要求 |
| --- | --- |
| IDE | 支持 HarmonyOS 6.0.0(20) / API 20 的 DevEco Studio |
| SDK | `targetSdkVersion` 与 `compatibleSdkVersion` 均为 `6.0.0(20)`，Stage 模型 |
| 设备 | HarmonyOS 手机真机或本地模拟器，`deviceTypes` 当前仅声明 `phone` |
| 依赖 | 仅 `@ohos/hypium`、`@ohos/hamock` 两个开发期依赖，锁文件 `oh-package-lock.json5` 已提交 |

本仓库不包含 `hvigorw` wrapper 脚本，请用 DevEco Studio 打开工程并构建，而不是直接执行命令行 `./hvigorw`。

## 快速开始

1. 克隆仓库：
   ```bash
   git clone https://github.com/celynnmoonlight/handheld-danmaku-harmonyos.git
   ```
2. 用 DevEco Studio 打开项目根目录，也就是包含 `build-profile.json5` 的目录。
3. 等待工程同步与 `ohpm` 依赖解析完成；如有提示，执行 `File > Sync and Refresh Project`。
4. 连接真机或启动模拟器，点击 `Run > Run 'entry'`。
5. 输入文字，点击「发送弹幕」，点击屏幕返回。

当前 `build-profile.json5` 的 `signingConfigs` 为空，只能构建未签名 HAP。需要签名包时请参考 [发布前清单](docs/PUBLISHING.md)。

## 使用

1. 在输入框写下要展示的内容，最多 100 字，键盘的发送键与页面按钮等效。
2. 应用自动进入横屏全屏展示，文字循环滚动；空内容会提示「请输入弹幕内容」。
3. 点击屏幕或按一次返回键结束展示，系统栏与竖屏方向自动恢复。

## 自定义

可改项集中在 `entry/src/main/ets/pages/Index.ets` 顶部与展示组件中。

| 位置 | 默认值 | 作用 |
| --- | --- | --- |
| `DANMAKU_FONT_SIZE` | `104` | 展示文字字号 |
| `DANMAKU_SPEED` | `150` | 滚动线速度，单位 vp/s，越大越快 |
| `.maxLength(100)` | `100` | 输入字数上限 |
| `letterSpacing: 3` | `3` | 字间距 |
| `.fontColor('#FFD43B')` | 亮黄 | 文字颜色 |
| `.textShadow(...)` | 橙色光晕 | 发光效果 |
| `.backgroundColor('#050505')` | 近黑 | 展示页背景 |

改动字号或字间距时，测量宽度用的参数必须与渲染参数保持一致，否则动画时长会算错。原理见 [实现说明](docs/IMPLEMENTATION.md)。

## 文档

| 文档 | 内容 |
| --- | --- |
| [实现说明](docs/IMPLEMENTATION.md) | 页面状态、窗口切换、文字测量、动画与退出恢复 |
| [发布前清单](docs/PUBLISHING.md) | 应用标识、签名、图标与版本号的替换事项 |
| [贡献指南](CONTRIBUTING.md) | 开发环境、提交规范、验证要求与 PR 流程 |
| [更新日志](CHANGELOG.md) | 各版本变更记录 |
| [安全政策](SECURITY.md) | 漏洞报告渠道与禁止入库的敏感材料 |
| [项目指引](AGENT.md) | 给 AI 协作者与贡献者的工程地图 |
| [许可证](LICENSE) / [署名声明](NOTICE) | Apache 2.0 条款与模板代码署名 |

## 路线图

以下想法均尚未实现，欢迎一起做：

1. 字号、速度、文字颜色与背景色的可视化设置
2. 常用语收藏与历史记录
3. 多行或多轨道弹幕、字体与描边选择
4. 竖屏展示方向切换、平板与大屏适配
5. 展示画面导出为图片或短视频

## 常见问题

| 问题 | 回答 |
| --- | --- |
| 为什么必须在真机或模拟器上验证 | 横屏方向、全屏布局与系统栏显隐依赖真实窗口 API |
| 返回键为什么没退出应用 | 展示态会先拦截返回键结束弹幕，再按一次才退出应用，这是防误触设计 |
| 很长的文字会被截断吗 | 不会显示省略号，滚动靠位移实现；但输入框上限为 100 字 |
| 需要联网或授权吗 | 都不需要，应用不保存输入内容，退出展示后文字不留存 |
| 支持平板吗 | 当前仅声明 `phone`，欢迎贡献大屏适配 |

## 隐私与权限

不联网、不申请权限、不读写外部存储、不采集数据、无三方运行时依赖。模板自带的备份扩展仅保留骨架，未写入任何业务数据。

## 贡献

欢迎 Issue 与 Pull Request，开始之前请先阅读 [贡献指南](CONTRIBUTING.md)，并使用 `.github` 下的模板提交。

## 许可证

采用 [Apache License 2.0](LICENSE)。模板生成部分的版权与署名说明见 [NOTICE](NOTICE)。
