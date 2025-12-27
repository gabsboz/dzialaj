import SwiftUI

struct ContentView: View {
    @StateObject private var store = ActivityStore()
    @StateObject private var settings = UserSettings()

    var body: some View {
        TabView {
            ContentViewMain(store: store)
                .tabItem {
                    Label("Aktywność", systemImage: "figure.walk")
                }

            StatsView(store: store, settings:settings)
                .tabItem {
                    Label("Statystyki", systemImage: "chart.bar")
                }

            SettingsView(settings: settings, store: store)
                .tabItem {
                    Label("Ustawienia", systemImage: "gear")
                }
        }
    }
}
