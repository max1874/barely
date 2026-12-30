<p align="right"><a href="README.md">English</a> · 简体中文</p>

<p align="center"><img src="docs/icon.png" alt="Barely 图标" width="112"></p>

<h1 align="center">Barely</h1>

<p align="center">隐藏 macOS 27.3 菜单栏里的蓝色胶囊：<b>系统与App保护覆盖</b>（System &amp; App Protection Override）指示器。<br>一个开关，后台什么都不留。</p>

<p align="center"><a href="https://github.com/max1874/barely/releases/latest"><b>下载 macOS 版</b></a></p>

<p align="center"><img src="docs/before-after-zh.png" alt="使用 Barely 前后的菜单栏：带蓝色图标和数字 3 的胶囊消失了，也没有别的图标补上来" width="760"></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/window-zh-dark.png">
    <img src="docs/window-zh-light.png" alt="Barely 的窗口：隐藏指示器的开关，以及正在控制这台 Mac 的 App" width="552">
  </picture>
</p>

## 隐藏的是什么

从 macOS 27.3 起，只要有拿到「系统与App保护覆盖」权限（以前叫「辅助功能」）的 App 在运行，比如 Raycast、Mac Mouse Fix、窗口管理和文本扩展工具，菜单栏就会一直挂着一个带蓝色图标和数字的胶囊。

<img src="docs/indicator.png" alt="System &amp; App Protection Override 指示器：黑色胶囊，里面是蓝色图标和数字 2" width="58">

在系统设置里关掉它的实时活动，macOS 会换上另一个菜单栏图标。Barely 隐藏这个胶囊，也不会让那个图标冒出来。

## 为什么不用留在后台

其他工具的做法是关掉胶囊的实时活动。macOS 会因此补上另一个图标，唤醒、解锁、登录以后还会再补，所以它们得一直开着，出现一次清一次。

Barely 让实时活动开着，只告诉菜单栏别画它。系统没有东西要补，也就没有第二个图标要清。

| | Barely | [Disbar](https://github.com/stuible/disbar) | [NoLive](https://github.com/syscl/NoLive) | [QuietAX](https://github.com/maxchang3/QuietAX) | [Protectionless](https://github.com/stephenrobles/Protectionless) |
|---|---|---|---|---|---|
| 常驻后台 | **否** | 是 | 是 | 是 | 是 |
| 第二个图标 | **不会出现** | 出现后清掉 | 出现后清掉 | 出现后清掉 | 出现后清掉或盖住 |
| 可以只留下某些 App 的胶囊 | 否 | **是** | **是** | **是** | 否 |

依据 2026 年 12 月 29 日各项目的 README。如果你希望陌生 App 控制 Mac 时仍有提醒，请用 Disbar：Barely 对所有 App 一律隐藏。

## 安装

1. 从 [Releases](https://github.com/max1874/barely/releases/latest) 下载 DMG，把 Barely 拖进「应用程序」。
2. 打开它，把开关打开。
3. 第一次会请你选择菜单栏的设置文件夹，已经帮你定位好，点「允许」。

如果你之前在系统设置里关掉过某些 App 的「实时活动」，请先重新打开。关着的时候 macOS 会显示另一个图标，那个图标 Barely 不负责隐藏。

关掉窗口，Barely 就彻底退出：没有 Dock 图标，没有菜单栏图标，没有登录项，也没有后台进程。设置会一直生效。

需要 macOS 27.3 或更高版本。已用 Developer ID 签名，并经过 Apple 公证。

## 卸载

**先把开关关掉**，再把 Barely 移到废纸篓。

我们不想让任何程序在后台运行，哪怕只是为了知道自己被删掉了。所以直接删除时，Barely 没法替你恢复设置，指示器会一直隐藏。已经删了？重新下载 Barely，把开关关掉，再删除就好。

## 常见问题

**安全吗？** Barely 只在菜单栏自己的一项设置里加一条记录。系统完整性保护（SIP）保持开启，不改任何 App 的权限，也从不联网。它不需要「完全磁盘访问权限」，也不需要「系统与App保护覆盖」。

**对哪些 App 有效？** 全部，包括以后新装的。这个指示器本来是提醒你有 App 能控制你的 Mac；隐藏以后，打开 Barely 就能看到是哪些 App。

**会隐藏麦克风、摄像头或录屏的提示吗？** 不会。

**打开开关时菜单栏为什么闪一下？** 已经画出来的胶囊，菜单栏重启后才会去掉，需要一两秒。打开着的 App 不受影响。

**怎么恢复？** 把开关关掉。

## 原理

这个胶囊是系统进程 `com.apple.accessibility.AXVisualSupportAgent` 的实时活动。实时活动被关掉时，它会改放一个菜单栏图标。

菜单栏自己还有一份「不显示哪些实时活动」的名单：`~/Library/Group Containers/com.apple.MenuBar/Library/Preferences/com.apple.MenuBar.plist` 里的 `MenuBarDeniedLiveActivityBundleIDs`。Barely 把这个进程加进名单。实时活动本身还开着，系统就不会去补图标，也就不需要在后台一直盯着、反复隐藏。

这项设置没有 Apple 的公开文档，以后的 macOS 更新可能会改变它。已在 macOS 27.3.1 上测试，包括锁屏、整夜睡眠和重启。如果在你的 Mac 上指示器又出现了，请[提一个 issue](https://github.com/max1874/barely/issues)。

## 构建

需要 Xcode 27.3。

```sh
make app   # build/Barely.app
```

## 帮忙让更多人看到

如果 Barely 让你的菜单栏清静了，点个 star，下一个被它烦到的人会更容易找到这里。

## 许可证

[MIT](LICENSE)
