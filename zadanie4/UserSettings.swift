import Foundation
import Combine

class UserSettings: ObservableObject {
    @Published var dailyStepGoal: Int {
        didSet { save() }
    }
    @Published var weightKg: Double {
        didSet { save() }
    }
    
    init() {
        let defaults = UserDefaults.standard
        self.dailyStepGoal = defaults.integer(forKey: "dailyStepGoal") > 0 ? defaults.integer(forKey: "dailyStepGoal") : 10000
        self.weightKg = defaults.double(forKey: "weightKg") > 0 ? defaults.double(forKey: "weightKg") : 70
    }
    
    func save() {
        let defaults = UserDefaults.standard
        defaults.set(dailyStepGoal, forKey: "dailyStepGoal")
        defaults.set(weightKg, forKey: "weightKg")
    }
}
