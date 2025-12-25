import SwiftUI

struct ContentView: View {

    @StateObject private var store = ActivityStore()

    var body: some View {
        TabView {

            ContentViewMain(store: store)
                .tabItem {
                    Label("Aktywność", systemImage: "figure.walk")
                }

            StatsView(store: store)
                .tabItem {
                    Label("Statystyki", systemImage: "chart.bar")
                }
        }
    }
}
