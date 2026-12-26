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
    /// macOS opens an app without a Dock icon behind the others and may not let it become active, so its
    /// window is ordered to the front too.
    func applicationDidFinishLaunching(_: Notification) {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.windows.first?.orderFrontRegardless()
    }

    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        app.activate()
        return true
    }

    /// Nothing has to keep running once the switch is set.
    func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool { true }
}
