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
    /// macOS does not bring an app without a Dock icon to the front by itself.
    func applicationDidFinishLaunching(_: Notification) { NSApp.activate() }

    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        app.activate()
        return true
    }

    /// Nothing has to keep running once the switch is set.
    func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool { true }
}
