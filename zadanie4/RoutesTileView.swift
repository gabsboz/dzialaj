import SwiftUI

struct RoutesTileView: View {
    @ObservedObject var store: ActivityStore

    var lastWeekActivities: [Activity] {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return store.activities
            .filter { $0.date >= weekAgo && !$0.route.isEmpty }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        ZStack {
            // Tło
            RoundedRectangle(cornerRadius: 28)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.purple.opacity(0.8),
                            Color.indigo.opacity(0.6)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .black.opacity(0.25), radius: 12, y: 6)

            VStack(alignment: .leading, spacing: 14) {

                // Header
                HStack {
                    Label("Moje trasy", systemImage: "map.fill")
                        .font(.title3.bold())
                        .foregroundColor(.white)

                    Spacer()

                    Text("7 dni")
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(.white.opacity(0.2))
                        .clipShape(Capsule())
                        .foregroundColor(.white)
                }

                if lastWeekActivities.isEmpty {
                    Spacer()

                    Label("Brak zapisanych tras", systemImage: "figure.walk")
                        .foregroundColor(.white.opacity(0.7))
                        .frame(maxWidth: .infinity)

                    Spacer()
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(lastWeekActivities) { activity in
                                RouteCard(activity: activity)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .frame(height: 260)
        .padding(.horizontal)
    }
}
