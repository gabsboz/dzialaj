import Foundation
import SwiftUI
import Combine

class UserSettings: ObservableObject {
    @Published var dailyStepGoal: Int {
        didSet { save() }
    }
    
    @Published var weightKg: Double {
        didSet { save() }
    }
    
    @Published var stepsColor: Color {
        didSet { save() }
    }
    
    @Published var distanceColor: Color {
        didSet { save() }
    }
    
    @Published var caloriesColor: Color {
        didSet { save() }
    }
    
    @Published var currentTimeLineColor: Color {
        didSet { save() }
    }

    private let defaults = UserDefaults.standard

    init() {
        // Cel kroków i waga
        self.dailyStepGoal = defaults.integer(forKey: "dailyStepGoal") > 0 ? defaults.integer(forKey: "dailyStepGoal") : 10000
        self.weightKg = defaults.double(forKey: "weightKg") > 0 ? defaults.double(forKey: "weightKg") : 70
        
        // Kolory (odczyt z UserDefaults lub domyślne)
        self.stepsColor = UserSettings.colorFromHex(defaults.string(forKey: "stepsColor")) ?? .green
        self.distanceColor = UserSettings.colorFromHex(defaults.string(forKey: "distanceColor")) ?? .blue
        self.caloriesColor = UserSettings.colorFromHex(defaults.string(forKey: "caloriesColor")) ?? .red
        self.currentTimeLineColor = UserSettings.colorFromHex(defaults.string(forKey: "currentTimeLineColor")) ?? .green
    }

    func save() {
        defaults.set(dailyStepGoal, forKey: "dailyStepGoal")
        defaults.set(weightKg, forKey: "weightKg")
        defaults.set(UserSettings.hexFromColor(stepsColor), forKey: "stepsColor")
        defaults.set(UserSettings.hexFromColor(distanceColor), forKey: "distanceColor")
        defaults.set(UserSettings.hexFromColor(caloriesColor), forKey: "caloriesColor")
        defaults.set(UserSettings.hexFromColor(currentTimeLineColor), forKey: "currentTimeLineColor")
    }

    // MARK: - Pomocnicze metody konwersji koloru <-> hex
    static func hexFromColor(_ color: Color) -> String {
        let uiColor = UIColor(color)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return String(format: "%02X%02X%02X%02X",
                      Int(red * 255),
                      Int(green * 255),
                      Int(blue * 255),
                      Int(alpha * 255))
    }

    static func colorFromHex(_ hex: String?) -> Color? {
        guard let hex = hex, hex.count == 8 else { return nil }
        let scanner = Scanner(string: hex)
        var hexNumber: UInt64 = 0
        guard scanner.scanHexInt64(&hexNumber) else { return nil }
        
        let r = Double((hexNumber & 0xFF000000) >> 24) / 255
        let g = Double((hexNumber & 0x00FF0000) >> 16) / 255
        let b = Double((hexNumber & 0x0000FF00) >> 8) / 255
        let a = Double(hexNumber & 0x000000FF) / 255
        
        return Color(red: r, green: g, blue: b, opacity: a)
    }
}
