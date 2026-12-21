import SwiftUI

/// A disclosure whose whole header row opens and closes it. The automatic macOS style reacts only to
/// a click on the chevron.
public struct FullRowDisclosureStyle: DisclosureGroupStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.easeInOut(duration: 0.15)) { configuration.isExpanded.toggle() }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .bold))
                        .rotationEffect(.degrees(configuration.isExpanded ? 90 : 0))
                        .frame(width: 8)
                        .accessibilityHidden(true)
                    configuration.label
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 4)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(configuration.isExpanded ? "Expanded" : "Collapsed")

            if configuration.isExpanded {
                VStack(alignment: .leading, spacing: 8) { configuration.content }
            }
        }
    }
}

extension DisclosureGroupStyle where Self == FullRowDisclosureStyle {
    /// Opens and closes the group from any point of its header row, not only from the chevron.
    public static var fullRow: FullRowDisclosureStyle { FullRowDisclosureStyle() }
}
