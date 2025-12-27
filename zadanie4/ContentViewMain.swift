//
//  ContentViewMain.swift
//  zadanie4
//
//  Created by plebs on 24/12/2025.
//

import SwiftUI
import CoreLocation
import Lottie

struct ContentViewMain: View {

    @StateObject private var activityManager = ActivityManager()
    @ObservedObject var store: ActivityStore
    @StateObject private var weatherManager = WeatherManager()
    @ObservedObject var settings = UserSettings()

    @State private var isActive = false
    @State private var showLottie = false

    @State private var locationName: String = "Nieznana lokalizacja"
    @State private var locationManager = CLLocationManager()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                Text("Monitor aktywności")
                    .font(.largeTitle)
                    .bold()

                // MARK: - Bieżąca aktywność z animacją
                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .fill(LinearGradient(colors: [Color.green.opacity(0.7), Color.cyan.opacity(0.3)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                    

                    VStack(spacing: 10) {
                        Text("Bieżąca aktywność")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)

                     
                        Text("Kroki: \(activityManager.steps)")
                            .font(.headline)
                            .foregroundColor(.white)
                            .animation(.easeOut, value: activityManager.steps)

                        Text(String(format: "Dystans: %.2f km", activityManager.distance))
                        Text(String(format: "Kalorie: %.1f kcal", activityManager.calories))

            
                        Text("Czas: \(formatDuration(activityManager.duration))")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))

                        Button(isActive ? "Stop" : "Start") {
                            if isActive {
                                activityManager.stopActivity()
                                if let activity = activityManager.makeActivity() {
                                    store.add(activity)
                                }
                                showLottie = false
                            } else {
                                activityManager.startActivity()
                         
                                showLottie = true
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

              
                    if showLottie {
                        AnimatedAmogus(show: $showLottie)
                            .frame(height: 150)
                            .padding(.bottom, 5)
                    }
                }
                .frame(height: 220)
                .padding(.horizontal)
              


                // MARK: - Pogoda i lokalizacja
                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .fill(LinearGradient(colors: [weatherManager.weatherColor, weatherManager.weatherColor.opacity(0.5)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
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

                // MARK: - Kroki dzisiaj z paskiem postępu
                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .fill(LinearGradient(colors: [Color.orange.opacity(0.7), Color.pink.opacity(0.6)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)

                    VStack(spacing: 10) {
                        Text("Kroki dzisiaj")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)

                        let todaySteps = store.activities
                            .filter { Calendar.current.isDate($0.date, inSameDayAs: Date()) }
                            .map(\.steps)
                            .reduce(0, +)

                        Text("\(todaySteps) / \(settings.dailyStepGoal) kroków")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))

                        ProgressView(value: Double(todaySteps), total: Double(settings.dailyStepGoal))
                            .progressViewStyle(LinearProgressViewStyle(tint: .green))
                            .frame(height: 10)
                            .padding(.horizontal)
                    }
                    .padding()
                }
                .frame(height: 150)
                .padding(.horizontal)

                // MARK: - Trasy ostatnich aktywności
                RoutesTileView(store: store)
                    .padding(.top, 20)
            }
            .padding(.vertical,20)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .onAppear {
            setupLocation()
        }
    }

 
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }

    private func setupLocation() {
        locationManager.delegate = LocationDelegate(locationName: $locationName)
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
}

// MARK: - Animowany Amogus
struct AnimatedAmogus: View {
    @Binding var show: Bool
    @State private var xOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            if show {
                LottieView(animationName: "amogus", loopMode: .loop)
                    .frame(width: 180, height: 180)
                    .offset(x: xOffset, y: geo.size.height - 110)
                    .onAppear {
                        // START – poza prawą krawędzią
                        xOffset = geo.size.width + 200

                        withAnimation(.linear(duration: 3)) {
                            // META – poza lewą krawędzią
                            xOffset = -200
                        }

                        // Zniknięcie po biegu
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            show = false
                        }
                    }
            }
        }
        .frame(height: 180)
        .offset(y: sin(xOffset/20) * 10)

        
    }
}


// MARK: - Delegat lokalizacji
class LocationDelegate: NSObject, CLLocationManagerDelegate {
    @Binding var locationName: String

    init(locationName: Binding<String>) {
        _locationName = locationName
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            if let placemark = placemarks?.first {
                DispatchQueue.main.async {
                    
                }
            }
        }
        manager.stopUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Błąd pobierania lokalizacji: \(error.localizedDescription)")
    }
}
