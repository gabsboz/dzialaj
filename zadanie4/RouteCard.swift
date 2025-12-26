import SwiftUI

struct RouteCard: View {
    let activity: Activity

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            RouteMapView(route: activity.route)
                .frame(width: 240, height: 140)
                .overlay(
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.4)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 18))

            VStack(alignment: .leading, spacing: 4) {
                Text(activity.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.white)

                Text(String(format: "%.2f km", activity.distance))
                    .font(.headline)
                    .foregroundColor(.white)

                Text(formatDuration(activity.duration))
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(10)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(radius: 6)
    }

    private func formatDuration(_ time: Double) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return "\(minutes)m \(seconds)s"
    }
}
