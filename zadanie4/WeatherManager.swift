import Foundation

class WeatherManager: ObservableObject {
    @Published var temperature: Double = 0
    @Published var description: String = ""

    private let apiKey = "TU_WSTAW_SWÓJ_API_KEY"
    
    func fetchWeather(for city: String) {
        let urlString = "https://api.openweathermap.org/data/2.5/weather?q=\(city)&appid=\(apiKey)&units=metric&lang=pl"
        
        guard let url = URL(string: urlString) else { return }

        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else { return }

            if let decoded = try? JSONDecoder().decode(WeatherResponse.self, from: data) {
                DispatchQueue.main.async {
                    self.temperature = decoded.main.temp
                    self.description = decoded.weather.first?.description ?? ""
                }
            }
        }.resume()
    }
}
