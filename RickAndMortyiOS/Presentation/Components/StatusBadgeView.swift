import SwiftUI

struct StatusBadgeView: View {
    let status: CharacterStatus

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Circle()
                .fill(Color.statusColor(for: status))
                .frame(width: 8, height: 8)
            Text(status.rawValue.capitalized)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("Status: \(status.rawValue.capitalized)"))
    }
}

#Preview {
    VStack(alignment: .leading) {
        StatusBadgeView(status: .alive)
        StatusBadgeView(status: .dead)
        StatusBadgeView(status: .unknown)
    }
    .padding()
}
