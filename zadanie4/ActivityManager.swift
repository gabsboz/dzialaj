import Foundation
import CoreMotion
import Combine

class ActivityManager: ObservableObject {

    private let pedometer = CMPedometer()
    private var timer: Timer?

    @Published var steps: Int = 0
    @Published var distance: Double = 0.0
    @Published var calories: Double = 0.0
    @Published var duration: TimeInterval = 0

    private var startDate: Date?
    private var endDate: Date?
    private var lastSteps: Int = 0

    
    private let met: Double = 3.5
    private let weight: Double = 65.0
    
    func makeActivity() -> Activity? {
        guard let start = startDate else { return nil }

        let finalDistance = distance > 0 ? distance : Double(steps) * 0.0008
        let finalCalories = calories > 0 ? calories : Double(steps) * 0.04

        return Activity(
            date: start,
            steps: steps,
            distance: finalDistance,
            duration: duration,
            calories: finalCalories
        )
    }


    func startActivity() {
        steps = 0
        distance = 0
        calories = 0
        duration = 0
        lastSteps = 0

        startDate = Date()

     
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.updateDuration()
        }

   
        if CMPedometer.isStepCountingAvailable() {
            pedometer.startUpdates(from: startDate!) { data, error in
                guard let data = data else { return }

                DispatchQueue.main.async {
                   
                    self.steps = data.numberOfSteps.intValue
                    if let dist = data.distance {
                        self.distance = dist.doubleValue / 1000
                    }

                   
                    self.updateCalories()
                }
            }
        }
    }

    func stopActivity() {
        pedometer.stopUpdates()
        timer?.invalidate()
        endDate = Date()
        updateDuration()
        updateCalories()
    }


    private func updateDuration() {
        guard let start = startDate else { return }
        duration = Date().timeIntervalSince(start)
    }

   
    private func updateCalories() {
        let stepsDelta = steps - lastSteps
        lastSteps = steps

   
        calories += Double(stepsDelta) * 0.04
    }
}

