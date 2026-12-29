<p align="right">English · <a href="README.zh-Hans.md">简体中文</a></p>

<p align="center"><img src="docs/icon.png" alt="Barely app icon" width="112"></p>

<h1 align="center">Barely</h1>

<p align="center">Hide the blue <b>System &amp; App Protection Override</b> pill in the macOS 27.3 menu bar.<br>One switch. Nothing keeps running.</p>

<p align="center"><a href="https://github.com/max1874/barely/releases/latest"><b>Download for macOS</b></a></p>

<p align="center"><img src="docs/before-after.png" alt="The menu bar before and after Barely: the pill with a blue icon and the number 3 is gone, and nothing takes its place" width="760"></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/window-dark.png">
    <img src="docs/window-light.png" alt="Barely's window: the switch that hides the indicator, and the apps that are controlling this Mac" width="552">
  </picture>
</p>

## What it hides

Since macOS 27.3, a pill with a blue icon and a number stays in the menu bar while apps with System & App Protection Override (called Accessibility before) are running: Raycast, Mac Mouse Fix, window managers, text expanders.

<img src="docs/indicator.png" alt="The System &amp; App Protection Override indicator: a black pill with a blue icon and the number 2" width="58">

Turning off its Live Activity in System Settings puts a second menu bar icon in its place. Barely hides the pill without that icon appearing.

## Why nothing has to keep running

Other apps hide the pill by turning its Live Activity off. macOS then puts a second icon in the menu bar, and adds it again after a wake, an unlock or a login, so those apps stay open to remove it each time.

Barely leaves the Live Activity on and tells the menu bar not to draw it. macOS has nothing to replace, so there is no second icon to chase.

| | Barely | [Disbar](https://github.com/stuible/disbar) | [NoLive](https://github.com/syscl/NoLive) | [QuietAX](https://github.com/maxchang3/QuietAX) | [Protectionless](https://github.com/stephenrobles/Protectionless) |
|---|---|---|---|---|---|
| Keeps running in the background | **No** | Yes | Yes | Yes | Yes |
| The second icon | **Never added** | Removed when it appears | Removed when it appears | Removed when it appears | Removed or covered when it appears |
| Can keep the pill for some apps | No | **Yes** | **Yes** | **Yes** | No |

From each project's README, December 29, 2026. If you want a warning when an app you don't know takes control, use Disbar: Barely hides the pill for every app.

## Install

1. Download the DMG from [Releases](https://github.com/max1874/barely/releases/latest) and drag Barely to Applications.
2. Open it and turn the switch on.
3. The first time, macOS asks for the menu bar's settings folder, already selected. Click **Allow**.

If you have already turned off Live Activity for some apps in System Settings, turn it back on for them. While it is off, macOS shows the second icon, which Barely does not hide.

Close the window and Barely is gone: no Dock icon, no menu bar icon, no login item, no background process. The setting stays.

Requires macOS 27.3 or later. Signed with Developer ID and notarized by Apple.

## Uninstall

**Turn the switch off first**, then move Barely to the Trash.

Barely does not run in the background, not even to notice that it is being deleted. So it cannot undo the setting for you, and the indicator would stay hidden. Already deleted it? Download Barely again, turn the switch off, and delete it.

## Questions

**Is it safe?** Barely adds one entry to one of the menu bar's own settings. System Integrity Protection stays on, no app permission changes, and Barely never goes online. It needs neither Full Disk Access nor System & App Protection Override.

**Which apps does it cover?** All of them, including apps you install later. The indicator is there to tell you that something can control your Mac; with it hidden, open Barely to see which apps are doing so.

**Does it hide the microphone, camera or screen recording indicators?** No.

**Why does the menu bar blink when I turn it on?** The menu bar only drops a pill it has already drawn when it restarts, which takes a second or two. Open apps are not affected.

**How do I get the indicator back?** Turn the switch off.

## How it works

The pill is a Live Activity owned by a system agent, `com.apple.accessibility.AXVisualSupportAgent`. When its Live Activity is turned off, the agent adds a menu bar icon instead.

The menu bar also keeps its own list of Live Activities it does not draw, `MenuBarDeniedLiveActivityBundleIDs` in `~/Library/Group Containers/com.apple.MenuBar/Library/Preferences/com.apple.MenuBar.plist`. Barely adds the agent to that list. The Live Activity stays on, so the agent has nothing to replace, and there is nothing to watch for or to hide again.

The setting is not documented by Apple and could change in a macOS update. Tested on macOS 27.3.1, including locking the Mac and sleeping overnight. Not yet tested across a restart; if the indicator comes back after one, please [open an issue](https://github.com/max1874/barely/issues).

## Build

Requires Xcode 27.3.

```sh
make app   # build/Barely.app
```

## Spread the word

If Barely cleaned up your menu bar, a star helps the next person find it.

## License

[MIT](LICENSE)
