//
//  ActivityStore.swift
//  zadanie4
//
//  Created by plebs on 24/12/2025.
//
import Combine 
import Foundation




class ActivityStore: ObservableObject {

    @Published var activities: [Activity] = []

    private let key = "activities"

    // iCloud store
    private let cloudStore = NSUbiquitousKeyValueStore.default

    init() {
        // Załaduj lokalnie + z iCloud
        load()
        
        // Obserwuj zmiany z iCloud
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(icloudDidChange),
            name: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: cloudStore
        )
    }

    func add(_ activity: Activity) {
        activities.append(activity)
        save()
    }

    private func save() {
        // Najpierw do UserDefaults
        if let data = try? JSONEncoder().encode(activities) {
            UserDefaults.standard.set(data, forKey: key)
            // Następnie do iCloud
            cloudStore.set(data, forKey: key)
            cloudStore.synchronize() // wysyłka do iCloud
        }
    }

    private func load() {
        // Spróbuj pobrać z iCloud
        if let data = cloudStore.data(forKey: key),
           let saved = try? JSONDecoder().decode([Activity].self, from: data) {
            activities = saved
            return
        }
        // Jeśli brak w iCloud, weź z UserDefaults
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([Activity].self, from: data) {
            activities = saved
        }
    }

    @objc private func icloudDidChange(_ notification: Notification) {
        load() // Aktualizujemy lokalnie przy zmianach w iCloud
    }
}
