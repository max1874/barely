import SwiftUI

@main
struct BarelyApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        Window("Barely", id: "main") { ContentView() }
            .windowStyle(.hiddenTitleBar)
            .windowResizability(.contentSize)
            .commands {
                CommandGroup(replacing: .help) {
                    Link("Barely on GitHub", destination: URL(string: "https://github.com/max1874/barely")!)
                }
            }
    }
}

/// Nothing has to keep running once the switch is set.
private final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool { true }
}
