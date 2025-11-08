import SwiftUI

struct AnalyticsViewAlt: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Progress")
                    .font(.largeTitle).bold()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 8)
                
                HStack(spacing: 16) {
                    StatCardAlt(icon: "star.fill", value: "0", title: "Total Points", color: .orange)
                    StatCardAlt(icon: "trophy.fill", value: "1", title: "Current Level", color: .yellow)
                }
                HStack(spacing: 16) {
                    StatCardAlt(icon: "flame.fill", value: "0 days", title: "Current Streak", color: .red)
                    StatCardAlt(icon: "checkmark.circle.fill", value: "0", title: "Habits Completed", color: .green)
                }
                // Additional analytics content...
                
                Spacer()
            }
            .padding()
        }
    }
}

private struct StatCardAlt: View {
    let icon: String
    let value: String
    let title: String
    let color: Color
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            Text(value)
                .font(.title3)
                .bold()
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .whiteCardAlt(cornerRadius: 20)
    }
}

// MARK: - Local White Card Modifier (unique to this file)
fileprivate struct WhiteCardAlt: ViewModifier {
    var cornerRadius: CGFloat = 20
    @Environment(\.colorScheme) private var colorScheme
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(.systemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
            .shadow(color: shadowColor, radius: 2, y: 1)
    }
    private var borderColor: Color {
        colorScheme == .light ? .clear : Color(.separator).opacity(0.18)
    }
    private var shadowColor: Color {
        colorScheme == .light ? Color.black.opacity(0.06) : .clear
    }
}

extension View {
    fileprivate func whiteCardAlt(cornerRadius: CGFloat = 20) -> some View {
        modifier(WhiteCardAlt(cornerRadius: cornerRadius))
    }
}
