# 实现说明

本文说明手持弹幕的页面状态、窗口切换与滚动动画，供二次开发与排障参考。全部业务代码集中在 `entry/src/main/ets/pages/Index.ets`。

## 状态字段

| 字段 | 作用 |
| --- | --- |
| `inputText` | 编辑页输入框内容，实时驱动字数显示 |
| `danmakuText` | 已发送的展示文本，与输入框内容分离，避免展示中被改写 |
| `isDisplaying` | 决定 `build()` 渲染编辑页还是展示页 |
| `danmakuOffset` | 展示文字的水平位移，动画实际驱动的状态 |
| `screenWidth` | `onAreaChange` 取得的展示容器真实宽度 |
| `animationToken` | 每次启动或退出自增的令牌，用于丢弃过期的延时回调 |

## 两个界面

| 界面 | 触发条件 | 关键行为 |
| --- | --- | --- |
| `editorPage()` | `isDisplaying` 为 false | 深色 UI、光晕装饰、输入框（上限 100 字）、字数提示、发送按钮 |
| `displayPage()` | `isDisplaying` 为 true | 纯黑底、单行大字、位移滚动、点击退出、`onAreaChange` 后启动动画 |

## 完整流程

1. **提交内容**：`sendDanmaku()` 先 `trim()`，为空则提示「请输入弹幕内容」并中止；键盘发送键与按钮走同一入口。
2. **窗口切换**：`setDisplayWindow(true)` 用 `window.getLastWindow()` 取主窗口，依次设置 `LANDSCAPE`、`setWindowLayoutFullScreen(true)`、`setWindowSystemBarEnable([])`。任一步失败会提示并保持编辑态，避免留下半沉浸状态。
3. **进入展示**：窗口切换成功后才写入 `danmakuText` 并置 `isDisplaying = true`，保证展示页只在窗口就绪后出现。
4. **取得宽度**：展示容器的 `onAreaChange` 回调拿到真实宽度写入 `screenWidth`，随后调用 `startDanmakuAnimation()`；宽度未就绪时不启动。
5. **测量时长**：`getTextWidth()` 调用 `getMeasureUtils().measureText()` 得到像素宽度，再用 `px2vp` 转成 vp；`travelDistance = screenWidth + textWidth`，`duration = max(round(travelDistance / DANMAKU_SPEED * 1000), 1000)` 毫秒。
6. **循环动画**：`danmakuOffset` 先置为屏宽，50 ms 后由 `animateTo({ duration, curve: Curve.Linear, iterations: -1 })` 过渡到 `-textWidth`，文字通过 `.translate({ x: danmakuOffset })` 位移，容器 `.clip(true)` 裁掉视口外内容。
7. **防重入**：每次启动自增 `animationToken` 并闭包保存，延时回调中比对令牌；退出时也自增，使在途动画回调失效。
8. **退出恢复**：`exitDanmaku()` 复位 `isDisplaying`、`danmakuOffset`、`screenWidth`，再调用 `setDisplayWindow(false)`，按相反顺序恢复系统栏、退出全屏、回到竖屏。`onBackPress()` 在展示态返回 `true` 拦截返回键。

## 关键公式

```text
textWidthVp     = px2vp(measureText(text, fontSize, fontWeight, letterSpacing))
travelDistance  = screenWidth + textWidthVp
duration(ms)    = max(round(travelDistance / 150 * 1000), 1000)
```

`150` 即 `DANMAKU_SPEED`，单位是 vp/s。分子用「屏宽 + 文本宽」而不是只算屏宽，是为了让文字整体穿过屏幕；因此长文本耗时更长，但视觉速度恒定。最短 1000 ms 是为了避免极短文本闪烁。

## 容易踩的坑

| 现象 | 原因 |
| --- | --- |
| 长文字滚动变快或提前重复 | 测量时用的字号、字重、字间距与渲染 `Text` 不一致，实测宽度偏小 |
| 首帧动画不生效 | `animateTo` 前需要一次布局完成，代码用 50 ms 延时等待；移除延时会造成状态合并 |
| 速度随设备变化 | 用了预估屏宽而非 `onAreaChange` 的真实容器宽度，或漏掉 `px2vp` 转换 |
| 反复进出后动画叠加 | 绕过了 `animationToken` 的令牌校验 |
| 退出后状态栏不恢复 | `setDisplayWindow(false)` 三步顺序被改动或中途抛异常 |

## 窗口调用顺序

展示时：横屏 → 全屏 → 隐藏系统栏。退出时：恢复系统栏 → 退出全屏 → 恢复竖屏。顺序相反是有意为之，先恢复系统栏可避免退出瞬间出现布局跳动。
