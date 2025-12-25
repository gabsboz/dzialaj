//
//  WeatherManager.swift
//  zadanie4
//
//  Created by plebs on 25/12/2025.
//

import Foundation
import Combine
import CoreLocation


import SwiftUI

extension WeatherManager {
    var weatherColor: Color {
        switch weatherDescription.lowercased() {
        case "bezchmurnie", "czysto", "słonecznie":
            return Color.yellow.opacity(0.7)
        case "półbezchmurnie", "pochmurno":
            return Color.gray.opacity(0.7)
        case "deszcz", "przelotny deszcz", "silny deszcz":
            return Color.blue.opacity(0.7)
        case "śnieg", "lekki śnieg", "silny śnieg":
            return Color.white.opacity(0.7)
        case "mgła", "szron mgłowy":
            return Color.gray.opacity(0.5)
        default:
            return Color.blue.opacity(0.5)
        }
    }
    
    var weatherIcon: String {
        switch weatherDescription.lowercased() {
        case "bezchmurnie", "czysto", "słonecznie":
            return "sun.max.fill"
        case "półbezchmurnie", "pochmurno":
            return "cloud.fill"
        case "deszcz", "przelotny deszcz", "silny deszcz":
            return "cloud.rain.fill"
        case "śnieg", "lekki śnieg", "silny śnieg":
            return "snow"
        case "mgła", "szron mgłowy":
            return "cloud.fog.fill"
        default:
            return "cloud.fill"
        }
    }
}


class WeatherManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var temperature: Double = 0
    @Published var weatherDescription: String = ""


    private let locationManager = CLLocationManager()
    
   
    private let weatherDescriptions: [Int: String] = [
        0: "bezchmurnie", 1: "czysto", 2: "półbezchmurnie", 3: "pochmurno",
        45: "mgła", 48: "szron mgłowy", 51: "lekki deszcz mżawka", 53: "umiarkowany deszcz mżawka",
        55: "gęsta mżawka", 56: "lekki deszcz ze śniegiem", 57: "gęsty deszcz ze śniegiem",
        61: "lekki deszcz", 63: "umiarkowany deszcz", 65: "silny deszcz",
        66: "lekki deszcz ze śniegiem", 67: "silny deszcz ze śniegiem",
        71: "lekki śnieg", 73: "umiarkowany śnieg", 75: "silny śnieg",
        77: "płatki śniegu", 80: "przelotny deszcz", 81: "umiarkowany przelotny deszcz",
        82: "intensywny przelotny deszcz", 85: "lekki śnieg przelotny",
        86: "silny śnieg przelotny", 95: "burza", 96: "burza z lekkim gradem",
        99: "burza z dużym gradem"
    ]

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    // Delegate – kiedy lokalizacja jest dostępna
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        fetchWeather(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
        // możemy zatrzymać dalsze aktualizacje, żeby nie pobierało ciągle
        locationManager.stopUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Błąd pobierania lokalizacji: \(error.localizedDescription)")
    }
    
    // Pobranie pogody po współrzędnych
    private func fetchWeather(latitude: Double, longitude: Double) {
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&current_weather=true"
        guard let url = URL(string: urlString) else { return }

        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else { return }

            if let decoded = try? JSONDecoder().decode(OpenMeteoResponse.self, from: data) {
                DispatchQueue.main.async {
                    self.temperature = decoded.current_weather.temperature
                    self.weatherDescription = self.weatherDescriptions[decoded.current_weather.weathercode] ?? "pogoda nieznana"

                }
            }
        }.resume()
    }
}

// Model JSON
struct OpenMeteoResponse: Codable {
    let current_weather: CurrentWeather

    struct CurrentWeather: Codable {
        let temperature: Double
        let weathercode: Int
    }
}

