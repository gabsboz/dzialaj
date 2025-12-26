import Foundation
import CoreLocation

extension CLLocationCoordinate2D: Codable {
    enum CodingKeys: CodingKey {
        case latitude, longitude
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(latitude, forKey: .latitude)
        try container.encode(longitude, forKey: .longitude)
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let lat = try container.decode(Double.self, forKey: .latitude)
        let lon = try container.decode(Double.self, forKey: .longitude)
        self.init(latitude: lat, longitude: lon)
    }
}

struct Activity: Identifiable, Codable {
    let id: UUID
    let date: Date
    let steps: Int
    let distance: Double
    let duration: Double
    let calories: Double
    var route: [CLLocationCoordinate2D] = []

    init(date: Date,
         steps: Int,
         distance: Double,
         duration: Double,
         calories: Double,
         route: [CLLocationCoordinate2D] = []) {
        self.id = UUID()
        self.date = date
        self.steps = steps
        self.distance = distance
        self.duration = duration
        self.calories = calories
        self.route = route
    }
}
