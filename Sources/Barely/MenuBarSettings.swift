import AppKit

/// The menu bar's own list of apps whose Live Activities it does not draw.
///
/// The System & App Protection Override indicator is a Live Activity owned by one system agent. When
/// the menu bar leaves it out, that agent still believes it is on screen, so macOS never adds the
/// fallback icon that appears when the Live Activity is turned off in System Settings.
@MainActor
enum MenuBarSettings {
    enum Failure: LocalizedError {
        case notRead, notSaved, notRestarted

        var errorDescription: String? {
            switch self {
            case .notRead: String(localized: "Barely could not read the menu bar’s settings.")
            case .notSaved: String(localized: "macOS did not save the change.")
            case .notRestarted: String(localized: "The menu bar did not restart. Log out and back in to finish.")
            }
        }
    }

    private static let folder = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Group Containers/com.apple.MenuBar/Library/Preferences", isDirectory: true)
    private static let domain = folder.appendingPathComponent("com.apple.MenuBar").path as CFString
    private static let key = "MenuBarDeniedLiveActivityBundleIDs" as CFString
    private static let indicator = "com.apple.accessibility.AXVisualSupportAgent"
    private static let bookmarkKey = "menuBarSettingsBookmark"

    // MARK: Access

    /// Reapplies the access given on an earlier launch, without ever prompting.
    static func restoreAccess() -> Bool {
        guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else { return false }
        var stale = false
        guard let url = try? URL(resolvingBookmarkData: data, options: .withSecurityScope, bookmarkDataIsStale: &stale),
              url.startAccessingSecurityScopedResource(), isReadable else { return false }
        if stale { remember(url) }
        return true
    }

    /// Choosing the folder in an Open panel gives access to it alone, so Full Disk Access is not needed.
    static func requestAccess() -> Bool {
        let chooser = OnlyFolder(folder)
        let panel = NSOpenPanel()
        panel.delegate = chooser
        panel.directoryURL = folder
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.showsHiddenFiles = true
        panel.prompt = String(localized: "Allow")
        panel.message = String(localized: "macOS protects the menu bar’s settings. Click Allow to give Barely this one folder.")
        guard panel.runModal() == .OK, let url = panel.url else { return false }
        _ = url.startAccessingSecurityScopedResource()
        guard isReadable else { return false }
        remember(url)
        return true
    }

    private static var isReadable: Bool {
        (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) != nil
    }

    private static func remember(_ url: URL) {
        guard let bookmark = try? url.bookmarkData(options: .withSecurityScope) else { return }
        UserDefaults.standard.set(bookmark, forKey: bookmarkKey)
    }

    // MARK: The list

    static func hidesIndicator() throws -> Bool { try denied().contains(indicator) }

    static func setHidesIndicator(_ hide: Bool) throws {
        let current = try denied()
        guard hide != current.contains(indicator) else { return }
        let list = current.filter { $0 != indicator } + (hide ? [indicator] : [])
        set(list)
        guard (try? denied()) == list else {
            set(current) // Or a refused change would still be read back as if it were saved.
            throw Failure.notSaved
        }
        // The menu bar shows the indicator again by itself, but only drops one it has drawn when it restarts.
        if hide { try restartMenuBar() }
    }

    private static func set(_ list: [String]) {
        CFPreferencesSetValue(key, list.isEmpty ? nil : list as CFArray, domain,
                              kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
    }

    /// CFPreferences reports a refused read as an unset key. Taking that for an empty list would drop
    /// the entries other apps have there, so anything but a clean read is an error.
    private static func denied() throws -> [String] {
        guard isReadable, CFPreferencesSynchronize(domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        else { throw Failure.notRead }
        guard let value = CFPreferencesCopyValue(key, domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        else { return [] }
        guard let list = value as? [String] else { throw Failure.notRead }
        return list
    }

    /// launchd starts both again at once; open apps are not affected.
    ///
    /// Control Center draws the volume and brightness sliders through the menu bar. If one is on screen
    /// when the menu bar goes, Control Center keeps the dead connection: its icon stays a speaker and
    /// the volume keys show no slider until it restarts too.
    private static func restartMenuBar() throws {
        guard stop("MenuBarAgent") else { throw Failure.notRestarted }
        _ = stop("ControlCenter")
    }

    private static func stop(_ name: String) -> Bool {
        let executable = "/System/Library/CoreServices/\(name).app/Contents/MacOS/\(name)"
        var pids = [pid_t](repeating: 0, count: Int(proc_listallpids(nil, 0)) + 64)
        let count = proc_listallpids(&pids, Int32(pids.count * MemoryLayout<pid_t>.stride))
        let stopped = pids.prefix(Int(max(count, 0))).filter { pid in
            var path = [UInt8](repeating: 0, count: Int(MAXPATHLEN))
            let length = proc_pidpath(pid, &path, UInt32(path.count))
            // Another logged-in user's process refuses the signal and is left alone.
            return length > 0 && String(decoding: path.prefix(Int(length)), as: UTF8.self) == executable
                && kill(pid, SIGTERM) == 0
        }
        return !stopped.isEmpty
    }
}

/// Accepts only the menu bar's settings folder. The folders above it stay open to find the way back.
private final class OnlyFolder: NSObject, NSOpenSavePanelDelegate {
    private let path: String

    init(_ folder: URL) { path = folder.resolvingSymlinksInPath().path }

    func panel(_ sender: Any, shouldEnable url: URL) -> Bool {
        (path + "/").hasPrefix(url.resolvingSymlinksInPath().path + "/")
    }

    func panel(_ sender: Any, validate url: URL) throws {
        guard url.resolvingSymlinksInPath().path != path else { return }
        throw CocoaError(.fileReadNoPermission, userInfo: [
            NSLocalizedDescriptionKey: String(localized: "Choose the “Preferences” folder Barely opened."),
        ])
    }
}
