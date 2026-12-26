import SwiftUI

/// Runs without a Dock icon (`LSUIElement`), so nothing is left there after the window closes, not even
/// among the Dock's recent apps.
@main
struct BarelyApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        Window("Barely", id: "main") { ContentView() }
            .windowStyle(.hiddenTitleBar)
            .windowResizability(.contentSize)
    }
}

private final class AppDelegate: NSObject, NSApplicationDelegate {
    /// macOS opens an app without a Dock icon behind the others, and turns down a plain `activate()` there.
    func applicationDidFinishLaunching(_: Notification) { NSApp.activate(ignoringOtherApps: true) }

    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        app.activate()
        return true
    }

    /// Nothing has to keep running once the switch is set.
    func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool { true }
}
