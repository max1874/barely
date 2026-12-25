import SwiftUI

struct ContentView: View {
    @State private var hasAccess = false
    /// The last known state, so the switch is right even before the folder can be read again.
    @AppStorage("hidesIndicator") private var isHidden = false
    @State private var controllers: [Controller] = []
    @State private var failure: MenuBarSettings.Failure?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Toggle(isOn: Binding(get: { isHidden }, set: setHidden)) {
                Text("Hide the indicator").font(.system(size: 15, weight: .semibold))
            }
            .toggleStyle(FadingSwitch())
            .padding(.horizontal, 14)
            if !controllers.isEmpty {
                Text("Controlling your Mac")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.leading, 14)
                    .padding(.top, 20)
                    .padding(.bottom, 7)
                ControllerList(controllers: controllers)
                if isHidden, !silenced.isEmpty {
                    Link(destination: Self.liveActivitySettings) {
                        Text("Turn Live Activity back on for \(silenced), or macOS shows another icon.")
                            .font(.system(size: 12))
                            .multilineTextAlignment(.leading)
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 12)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 20)
        .frame(width: 440)
        .animation(.smooth(duration: 0.3), value: controllers)
        .alert(isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } }), error: failure) {}
        .task {
            hasAccess = MenuBarSettings.restoreAccess()
            while !Task.isCancelled {
                refresh()
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    private static let liveActivitySettings =
        URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility")!

    private var silenced: String {
        controllers.filter(\.liveActivityIsOff).map(\.name).formatted(.list(type: .and))
    }

    private func refresh() {
        controllers = Controller.current()
        if hasAccess, let hides = try? MenuBarSettings.hidesIndicator() { isHidden = hides }
    }

    private func setHidden(_ hide: Bool) {
        if !hasAccess { hasAccess = MenuBarSettings.requestAccess() }
        guard hasAccess else { return }
        do {
            try MenuBarSettings.setHidesIndicator(hide)
        } catch {
            failure = error as? MenuBarSettings.Failure
        }
        refresh()
    }
}

private struct ControllerList: View {
    let controllers: [Controller]

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(controllers) { app in
                    HStack(spacing: 12) {
                        Image(nsImage: app.icon).resizable().frame(width: 30, height: 30)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(verbatim: app.name).font(.system(size: 13, weight: .medium))
                            if !app.detail.isEmpty {
                                Text(verbatim: app.detail).font(.system(size: 12)).foregroundStyle(.secondary)
                            }
                        }
                        .lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .frame(height: 46)
                    .overlay(alignment: .top) { if app != controllers.first { Divider() } }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, 14)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(height: min(CGFloat(controllers.count), 6.5) * 46)
        .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 14))
    }
}
