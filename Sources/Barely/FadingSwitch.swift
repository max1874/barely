import SwiftUI

/// The app icon as a switch: turned on, a lit knob whose trail fades until nothing is left.
struct FadingSwitch: ToggleStyle {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let isOn = configuration.isOn
        Button { configuration.isOn.toggle() } label: {
            HStack {
                configuration.label
                Spacer()
                ZStack(alignment: isOn ? .trailing : .leading) {
                    Capsule().fill(.primary.opacity(colorScheme == .dark ? 0.14 : 0.1))
                    Capsule().fill(Self.trail).opacity(isOn ? 1 : 0)
                    Circle().fill(.white)
                        .padding(2.5)
                        .shadow(color: .black.opacity(0.2), radius: 1.5, y: 0.5)
                }
                .frame(width: 42, height: 24)
                .animation(reduceMotion ? nil : .smooth(duration: 0.3), value: isOn)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label } }
    }

    private static let trail = LinearGradient(stops: [
        .init(color: Color(red: 0.42, green: 0.24, blue: 0.94).opacity(0), location: 0),
        .init(color: Color(red: 0.23, green: 0.27, blue: 0.94).opacity(0.6), location: 0.32),
        .init(color: Color(red: 0.18, green: 0.55, blue: 1), location: 0.62),
        .init(color: Color(red: 0.53, green: 0.89, blue: 1), location: 1),
    ], startPoint: .leading, endPoint: .trailing)
}
