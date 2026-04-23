import SwiftUI

struct StatusFilterChips: View {
    @Binding var selection: CharacterStatus?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.s) {
                chip(label: "All", isSelected: selection == nil) {
                    selection = nil
                }
                ForEach(CharacterStatus.allCases, id: \.self) { status in
                    chip(label: status.rawValue.capitalized, isSelected: selection == status) {
                        selection = (selection == status) ? nil : status
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.l)
            .padding(.vertical, Theme.Spacing.s)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Filter by status")
    }

    @ViewBuilder
    private func chip(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, Theme.Spacing.m)
                .padding(.vertical, Theme.Spacing.s)
                .background(
                    Capsule().fill(isSelected ? Color.accentColor : Color(.systemGray6))
                )
                .foregroundStyle(isSelected ? Color.white : Color.primary)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
