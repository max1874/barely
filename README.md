# Barely

Hide the System & App Protection Override indicator that macOS 27.3 adds to the menu bar: the blue pill with a number that stays there while apps such as Raycast or Mac Mouse Fix are running.

One switch. Nothing keeps running in the background.

## How it works

The indicator is a Live Activity that belongs to a system agent. Turning it off in System Settings makes macOS put a second icon in its place. Barely adds the agent to the menu bar's own list of Live Activities it does not draw (`MenuBarDeniedLiveActivityBundleIDs`), so macOS has nothing to replace.

- The first time, you choose the menu bar's settings folder in an Open panel. That gives Barely access to that folder only.
- Turning the switch on restarts the menu bar, which takes a second or two. Open apps are not affected.
- The whole indicator is hidden, including for apps you install later. Open Barely to see which apps are controlling your Mac.
- App permissions do not change.

Turn the switch off before deleting Barely, or the indicator stays hidden.

## Build

Requires macOS 27.3 and Xcode 27.3.

```sh
make app
```

## License

MIT
