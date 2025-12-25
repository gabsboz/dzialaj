//
//  ContentViewMain.swift
//  zadanie4
//
//  Created by plebs on 24/12/2025.
//

import Foundation
import SwiftUI

struct ContentViewMain: View {

    @StateObject private var activityManager = ActivityManager()
    @ObservedObject var store: ActivityStore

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

                    if let activity = activityManager.makeActivity() {
                        store.add(activity)
                    }
                } else {
                    activityManager.startActivity()
                }
                isActive.toggle()
            }
            .padding()
            .background(isActive ? Color.red : Color.green)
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
