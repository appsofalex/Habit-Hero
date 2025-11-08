import SwiftUI

struct AnalyticsView2: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Progress (Demo 2)")
                    .font(.largeTitle).bold()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 8)
                
                HStack(spacing: 16) {
                    StatCard2(title: "Total Points", value: "0", icon: "star.fill", color: .orange)
                    StatCard2(title: "Current Level", value: "1", icon: "trophy.fill", color: .yellow)
                }
                HStack(spacing: 16) {
                    StatCard2(title: "Current Streak", value: "0 days", icon: "flame.fill", color: .red)
                    StatCard2(title: "Habits Completed", value: "0", icon: "checkmark.circle.fill", color: .green)
                }
                
                Spacer()
            }
            .padding()
        }
    }
}

private struct StatCard2: View {
    let title: String
    let value: String
    let icon: String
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
        .whiteCard2(cornerRadius: 20)
    }
}

// MARK: - Unique White Card for This File (to avoid redeclaration)
private struct WhiteCard2: ViewModifier {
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
    fileprivate func whiteCard2(cornerRadius: CGFloat = 20) -> some View {
        modifier(WhiteCard2(cornerRadius: cornerRadius))
    }
}
