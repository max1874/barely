import SwiftUI

struct ContentView: View {
    @State private var hasAccess = false
    @State private var isHidden = false
    @State private var controllers: [Controller] = []
    @State private var failure: MenuBarSettings.Failure?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MenuBarPreview(count: isHidden ? 0 : controllers.count)
            Toggle(isOn: Binding(get: { isHidden }, set: setHidden)) {
                Text("Hide the indicator")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .toggleStyle(.switch)
            .controlSize(.large)
            .padding(.vertical, 20)
            if !controllers.isEmpty {
                Text("Controlling your Mac")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.leading, 2)
                    .padding(.bottom, 7)
                ControllerList(controllers: controllers)
            }
            if isHidden {
                Text("New apps will not appear in the menu bar either.")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .padding(.leading, 2)
                    .padding(.top, controllers.isEmpty ? 0 : 11)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 18)
        .frame(width: 440)
        .animation(.smooth(duration: 0.3), value: isHidden)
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

    private func refresh() {
        controllers = Controller.current()
        if hasAccess { isHidden = MenuBarSettings.hidesIndicator }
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

/// The right end of the menu bar, as it looks with the switch in its current position.
private struct MenuBarPreview: View {
    let count: Int

    var body: some View {
        HStack(spacing: 13) {
            if count > 0 {
                HStack(spacing: 8) {
                    Image(systemName: "square.3.layers.3d.top.filled").foregroundStyle(.blue)
                    Text(count, format: .number).fontWeight(.semibold)
                }
                .padding(.horizontal, 10)
                .frame(height: 23)
                .background(.black, in: .capsule)
                .transition(.scale(scale: 0.6, anchor: .trailing).combined(with: .opacity))
            }
            Image(systemName: "wifi")
            Image(systemName: "battery.100percent")
            Image(systemName: "switch.2")
            TimelineView(.everyMinute) { context in
                HStack(spacing: 8) {
                    Text(context.date, format: .dateTime.weekday().month().day())
                    Text(context.date, format: .dateTime.hour().minute())
                }
            }
        }
        .font(.system(size: 13, weight: .medium))
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, alignment: .trailing)
        .frame(height: 29)
        .background(.black.opacity(0.38))
        .frame(height: 74, alignment: .top)
        .background(LinearGradient(colors: [Color(red: 0.06, green: 0.14, blue: 0.29), Color(red: 0.23, green: 0.31, blue: 0.53)],
                                   startPoint: .top, endPoint: .bottom))
        .clipShape(.rect(cornerRadius: 12))
        .accessibilityHidden(true)
    }
}
