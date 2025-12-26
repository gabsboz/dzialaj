import SwiftUI

struct RoutesView: View {
    @ObservedObject var store: ActivityStore

    @State private var selectedActivity: Activity?

    var lastWeekActivities: [Activity] {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return store.activities.filter { $0.date >= weekAgo }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            Text("Moje trasy")
                .font(.headline)

            ScrollView(.horizontal) {
                HStack(spacing: 16) {
                    ForEach(lastWeekActivities) { activity in
                        Button {
                            selectedActivity = activity
                        } label: {
                            VStack {
                                Text(activity.date, style: .date)
                                    .font(.caption)
                                RouteMapView(route: activity.route)
                                    .frame(width: 250)
                            }
                        }
                    }
                }
            }
        }
    }
}
