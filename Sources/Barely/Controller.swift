import AppKit

/// An app the indicator counts, and what it is using.
struct Controller: Identifiable, Equatable {
    let id: String
    let name: String
    let path: String?
    /// Listens to the keyboard and mouse everywhere, not only in the apps in `targets`.
    var usesInput = false
    var targets: [String] = []
    /// Turned off for this app in System Settings, which makes macOS show a menu bar icon instead.
    var liveActivityIsOff = false

    var icon: NSImage {
        path.map(NSWorkspace.shared.icon(forFile:)) ?? NSWorkspace.shared.icon(for: .applicationBundle)
    }

    var detail: String {
        ((usesInput ? [String(localized: "Keyboard and mouse")] : []) + targets).joined(separator: String(localized: ", "))
    }

    /// The same record the indicator is drawn from. Reading it needs no permission.
    static func current() -> [Controller] {
        let domain = "com.apple.universalaccess" as CFString
        CFPreferencesAppSynchronize(domain)
        guard let data = CFPreferencesCopyAppValue("DisplayInUseState" as CFString, domain) as? Data,
              let state = try? PropertyListDecoder().decode(State.self, from: data) else { return [] }
        let silenced = CFPreferencesCopyAppValue("APIUsageLiveActivityHiddenClients" as CFString, domain) as? [String] ?? []
        var found: [String: Controller] = [:]
        for use in state.usage {
            let source = use.source
            var app = found[source.identityKey]
                ?? Controller(id: source.identityKey, name: source.displayName, path: source.bundlePath,
                              liveActivityIsOff: silenced.contains { source.identityKey.hasSuffix(":" + $0) })
            if use.target.identityKey == "*allApps" {
                app.usesInput = true
            } else if use.target.identityKey != source.identityKey, !app.targets.contains(use.target.displayName) {
                app.targets.append(use.target.displayName)
            }
            found[source.identityKey] = app
        }
        return found.values.sorted {
            let order = $0.name.localizedStandardCompare($1.name)
            return order == .orderedSame ? $0.id < $1.id : order == .orderedAscending
        }
    }

    private struct State: Decodable {
        struct Use: Decodable { let source, target: App }
        struct App: Decodable {
            let identityKey: String
            let displayName: String
            let bundlePath: String?
        }
        let usage: [Use]
    }
}
