import SwiftUI

struct ContentView: View {

    @StateObject private var activityManager = ActivityManager()
    @State private var isActive = false

    var body: some View {
        VStack(spacing: 20) {

            Text("Monitor aktywności")
                .font(.title)
                .bold()

            Text("Kroki: \(activityManager.steps)")
            Text(String(format: "Dystans: %.2f km", activityManager.distance))
            Text("Czas: \(formatTime(activityManager.duration))")
            Text(String(format: "Kalorie: %.1f kcal", activityManager.calories))

            Button(isActive ? "Stop" : "Start") {
                if isActive {
                    activityManager.stopActivity()
                } else {
                    activityManager.startActivity()
                }
                isActive.toggle()
            }
            .padding()
            .background(isActive ? .red : .green)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .padding()
    }

    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    ContentView()
}

