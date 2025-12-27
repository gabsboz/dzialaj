import Foundation
import CoreMotion
import Combine
import UserNotifications
import CoreLocation
import UIKit

class ActivityManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var steps: Int = 0
    @Published var distance: Double = 0.0
    @Published var calories: Double = 0.0
    @Published var duration: TimeInterval = 0
    @Published var route: [CLLocationCoordinate2D] = []

    private let pedometer = CMPedometer()
    private var timer: Timer?
    private var startDate: Date?
    private var endDate: Date?
    private var lastSteps: Int = 0
    private var dailyStepsNotified: Set<Int> = []

    private let locationManager = CLLocationManager()
    private let met: Double = 3.5
    private let weight: Double = 65.0

    override init() {
        super.init()
        requestNotificationPermission()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func startActivity() {
        steps = 0
        distance = 0
        calories = 0
        duration = 0
        lastSteps = 0
        route = []
        dailyStepsNotified.removeAll()

        startDate = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.updateDuration()
        }
        notifyStart()

        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()

        if CMPedometer.isStepCountingAvailable() {
            pedometer.startUpdates(from: startDate!) { data, error in
                guard let data = data else { return }
                DispatchQueue.main.async {
                    self.steps = data.numberOfSteps.intValue
                    if let dist = data.distance {
                        self.distance = dist.doubleValue / 1000
                    }
                    self.updateCalories()
                    self.checkStepMilestones()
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
        locationManager.stopUpdatingLocation()
    }

    func makeActivity() -> Activity? {
        guard let start = startDate else { return nil }
        let finalDistance = distance > 0 ? distance : Double(steps) * 0.0008
        let finalCalories = calories > 0 ? calories : Double(steps) * 0.04
        return Activity(
            date: start,
            steps: steps,
            distance: finalDistance,
            duration: duration,
            calories: finalCalories,
            route: route
        )
    }

    // MARK: - Lokalizacja
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        route.append(location.coordinate)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Błąd lokalizacji: \(error.localizedDescription)")
    }

    // MARK: - Powiadomienia
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Błąd przy proszeniu o powiadomienia: \(error.localizedDescription)")
            }
        }
    }

    func notifyStart() {
        sendNotification(title: "Trening", body: "Lecimy z treningiem!")
    }

    private func sendNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

      
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }


    private func checkStepMilestones() {
        let milestones = [5000, 10000, 25000]
        for milestone in milestones {
            if steps >= milestone && !dailyStepsNotified.contains(milestone) {
                sendNotification(title: "Osiągnięcie!", body: "Osiągnąłeś \(milestone) kroków!")
                dailyStepsNotified.insert(milestone)
            }
        }

        let record = getTodayRecord()
        if steps > record && !dailyStepsNotified.contains(-1) {
            sendNotification(title: "Nowy rekord!", body: "Pobiłeś swój rekord: \(steps)!")
            dailyStepsNotified.insert(-1)
        }
    }

    private func getTodayRecord() -> Int {
        let today = Calendar.current.startOfDay(for: Date())
        return ActivityStore().activities
            .filter { Calendar.current.isDate($0.date, inSameDayAs: today) }
            .map { $0.steps }
            .max() ?? 0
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
