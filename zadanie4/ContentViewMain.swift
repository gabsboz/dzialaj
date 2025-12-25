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
    @StateObject private var weatherManager = WeatherManager()

    @State private var isActive = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                Text("Monitor aktywności")
                    .font(.largeTitle)
                    .bold()

            
                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .fill(LinearGradient(colors: [Color.green.opacity(0.7), Color.green.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)

                    VStack(spacing: 10) {
                        Text("Bieżąca aktywność")
                            .font(.headline)
                            .foregroundColor(.white)

                        Text("Kroki: \(activityManager.steps)")
                        Text(String(format: "Dystans: %.2f km", activityManager.distance))
                        Text(String(format: "Kalorie: %.1f kcal", activityManager.calories))

                        Button(isActive ? "Stop" : "Start") {
                            if isActive {
                                activityManager.stopActivity()
                                if let activity = activityManager.makeActivity() {
                                    store.add(activity)
                                }
                            } else {
                                activityManager.startActivity()
                                activityManager.notifyStart()
                            }
                            isActive.toggle()
                        }
                        .padding()
                        .background(isActive ? Color.red : Color.white.opacity(0.8))
                        .foregroundColor(isActive ? .white : .green)
                        .cornerRadius(12)
                    }
                    .padding()
                    .foregroundColor(.white)
                }
                .frame(height: 200)
                .padding(.horizontal)

           
                
                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .fill(LinearGradient(colors: [weatherManager.weatherColor, weatherManager.weatherColor.opacity(0.5)],
                                             startPoint: .topLeading,
                                             endPoint: .bottomTrailing))
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)

                    VStack(spacing: 10) {
                        Text("Pogoda teraz")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Image(systemName: weatherManager.weatherIcon)
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                        
                        Text("\(Int(weatherManager.temperature))°C")
                            .font(.largeTitle)
                            .bold()
                            .foregroundColor(.white)
                        
                        Text(weatherManager.weatherDescription)
                            .font(.title3)
                            .foregroundColor(.white)
                    }
                    .padding()
                }
                .frame(height: 150)
                .padding(.horizontal)
                .padding(.vertical, 20)


       
                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .fill(LinearGradient(colors: [Color.orange.opacity(0.7), Color.orange.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)

                    VStack(spacing: 10) {
                        Text("Kroki dzisiaj")
                            .font(.headline)
                            .foregroundColor(.white)

                        let todaySteps = store.activities
                            .filter { Calendar.current.isDate($0.date, inSameDayAs: Date()) }
                            .map(\.steps)
                            .reduce(0, +)

                        Text("\(todaySteps)")
                            .font(.largeTitle)
                            .bold()
                    }
                    .padding()
                }
                .frame(height: 150)
                .padding(.horizontal)

            }
            .padding(.vertical,20)
            
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }
}

