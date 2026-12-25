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

/// Nothing has to keep running once the switch is set.
private final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool { true }
}
