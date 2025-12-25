//
//  ActivityManager.swift
//  zadanie4
//

import Foundation
import CoreMotion
import Combine
import UserNotifications



class ActivityManager: ObservableObject {
    
    // MARK: - Public properties
    @Published var steps: Int = 0
    @Published var distance: Double = 0.0
    @Published var calories: Double = 0.0
    @Published var duration: TimeInterval = 0
    
    // MARK: - Private properties
    private let pedometer = CMPedometer()
    private var timer: Timer?
    private var startDate: Date?
    private var endDate: Date?
    private var lastSteps: Int = 0
    private var dailyStepsNotified: Set<Int> = []
    
    private let met: Double = 3.5
    private let weight: Double = 65.0
    
    // MARK: - Init
    init() {
        requestNotificationPermission()
    }
    
    // MARK: - Public methods
    func startActivity() {
        steps = 0
        distance = 0
        calories = 0
        duration = 0
        lastSteps = 0
        dailyStepsNotified.removeAll()
        
        startDate = Date()
        
        // Timer do liczenia czasu
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.updateDuration()
        }
        
        notifyStart() // powiadomienie startu
        
        // Pedometer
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
            calories: finalCalories
        )
    }
    
    // MARK: - Notifications
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Błąd przy proszeniu o powiadomienia: \(error.localizedDescription)")
            }
        }
    }
    
    // Publiczna metoda do powiadomienia startu treningu
    func notifyStart() {
        sendNotification(title: "Trening", body: "Lecimy z treningiem ziomek!")
    }
    
    // Prywatna metoda wysyłania powiadomień
    private func sendNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil // natychmiast
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Błąd dodawania powiadomienia: \(error.localizedDescription)")
            } else {
                print("Powiadomienie wysłane: \(title) - \(body)")
            }
        }
    }

    private func checkStepMilestones() {
        let todaySteps = steps
        let milestones = [5000, 10000, 25000]
        
        for milestone in milestones {
            if todaySteps >= milestone && !dailyStepsNotified.contains(milestone) {
                sendNotification(title: "Osiągnięcie!", body: "Osiągnąłeś \(milestone) kroków dzisiaj!")
                dailyStepsNotified.insert(milestone)
            }
        }
        
        // Sprawdzenie rekordu dziennego
        let record = getTodayRecord()
        if todaySteps > record && !dailyStepsNotified.contains(-1) {
            sendNotification(title: "Nowy rekord!", body: "Pobiłeś swój dotychczasowy rekord kroków: \(todaySteps)!")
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
    
    // MARK: - Private helpers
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
