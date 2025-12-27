import SwiftUI
import Charts

struct ActivitySummary: Identifiable {
    let id = UUID()
    let date: Date
    let steps: Int
    let distance: Double
    let calories: Double
}

struct StatsView: View {
    @ObservedObject var store: ActivityStore
    @ObservedObject var settings: UserSettings

    enum Period: String, CaseIterable {
        case day = "Dzień"
        case week = "Tydzień"
        case month = "Miesiąc"
    }

    @State private var period: Period = .day

    // Filtrowanie aktywności wg wybranego okresu
    var filteredActivities: [Activity] {
        let calendar = Calendar.current
        let now = Date()

        switch period {
        case .day:
            return store.activities.filter { calendar.isDate($0.date, inSameDayAs: now) }
        case .week:
            let interval = calendar.dateInterval(of: .weekOfYear, for: now)!
            return store.activities.filter { interval.contains($0.date) }
        case .month:
            let interval = calendar.dateInterval(of: .month, for: now)!
            return store.activities.filter { interval.contains($0.date) }
        }
    }

    // Oś czasu dla wykresu
    var timeline: [Date] {
        let calendar = Calendar.current
        let now = Date()

        switch period {
        case .day:
            let start = calendar.startOfDay(for: now)
            return (0..<24).compactMap { calendar.date(byAdding: .hour, value: $0, to: start) }
        case .week:
            let interval = calendar.dateInterval(of: .weekOfYear, for: now)!
            return stride(from: interval.start, through: interval.end, by: 60 * 60 * 24).map { calendar.startOfDay(for: $0) }
        case .month:
            let interval = calendar.dateInterval(of: .month, for: now)!
            return stride(from: interval.start, to: interval.end, by: 60 * 60 * 24).map { calendar.startOfDay(for: $0) }
        }
    }

    // Sumowanie danych dla osi czasu
    var summarizedActivities: [ActivitySummary] {
        let calendar = Calendar.current

        let grouped = Dictionary(grouping: filteredActivities) { activity -> Date in
            switch period {
            case .day:
                let components = calendar.dateComponents([.year, .month, .day, .hour], from: activity.date)
                return calendar.date(from: components)!
            case .week, .month:
                return calendar.startOfDay(for: activity.date)
            }
        }

        return timeline.map { date in
            let values = grouped[date] ?? []

            return ActivitySummary(
                date: date,
                steps: values.map(\.steps).reduce(0, +),
                distance: values.map(\.distance).reduce(0, +),
                calories: values.map(\.calories).reduce(0, +)
            )
        }
    }

    // Szerokość wykresu w zależności od okresu
    func chartWidth() -> CGFloat {
        switch period {
        case .day: return CGFloat(summarizedActivities.count) * 20
        case .week: return CGFloat(summarizedActivities.count) * 50
        case .month: return CGFloat(summarizedActivities.count) * 15
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {

            Text("Statystyki")
                .font(.largeTitle)
                .bold()

            Picker("Okres", selection: $period) {
                ForEach(Period.allCases, id: \.self) { Text($0.rawValue) }
            }
            .pickerStyle(.segmented)

            // MARK: - Wykres kroków
            ScrollView(.horizontal, showsIndicators: false) {
                Chart {
                    ForEach(summarizedActivities) { activity in
                        BarMark(
                            x: .value("Czas", activity.date),
                            y: .value("Kroki", activity.steps)
                        )
                        .foregroundStyle(settings.stepsColor)
                        .cornerRadius(4)
                    }

                    if period == .day {
                        RuleMark(x: .value("Dziś", Date()))
                            .lineStyle(StrokeStyle(lineWidth: 2, dash: [5]))
                            .foregroundStyle(settings.currentTimeLineColor)
                    }
                }
                .frame(width: chartWidth(), height: 180)
                .chartYAxisLabel("Kroki")
                .chartYScale(domain: .automatic(includesZero: false))
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)

            // MARK: - Wykres dystansu
            ScrollView(.horizontal, showsIndicators: false) {
                Chart {
                    ForEach(summarizedActivities) { activity in
                        AreaMark(
                            x: .value("Czas", activity.date),
                            y: .value("Dystans", activity.distance)
                        )
                        .foregroundStyle(
                            LinearGradient(colors: [settings.distanceColor.opacity(0.4), .clear],
                                           startPoint: .top,
                                           endPoint: .bottom)
                        )

                        LineMark(
                            x: .value("Czas", activity.date),
                            y: .value("Dystans", activity.distance)
                        )
                        .foregroundStyle(settings.distanceColor)

                        if period == .day {
                            RuleMark(x: .value("Dziś", Date()))
                                .lineStyle(StrokeStyle(lineWidth: 2, dash: [5]))
                                .foregroundStyle(settings.currentTimeLineColor)
                        }
                    }
                }
                .frame(width: chartWidth(), height: 180)
                .chartYAxisLabel("Kilometry")
                .chartYScale(domain: .automatic(includesZero: false))
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)

            // MARK: - Wykres kalorii
            ScrollView(.horizontal, showsIndicators: false) {
                Chart {
                    ForEach(summarizedActivities) { activity in
                        AreaMark(
                            x: .value("Czas", activity.date),
                            y: .value("Kalorie", activity.calories)
                        )
                        .foregroundStyle(
                            LinearGradient(colors: [settings.caloriesColor.opacity(0.4), .clear],
                                           startPoint: .top,
                                           endPoint: .bottom)
                        )

                        LineMark(
                            x: .value("Czas", activity.date),
                            y: .value("Kalorie", activity.calories)
                        )
                        .foregroundStyle(settings.caloriesColor)

                        if period == .day {
                            RuleMark(x: .value("Dziś", Date()))
                                .lineStyle(StrokeStyle(lineWidth: 2, dash: [5]))
                                .foregroundStyle(settings.currentTimeLineColor)
                        }
                    }
                }
                .frame(width: chartWidth(), height: 180)
                .chartYAxisLabel("Kalorie")
                .chartYScale(domain: .automatic(includesZero: false))
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
        }
        .padding()
    }
}
