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

    init() {
        load()
    }

    func add(_ activity: Activity) {
        activities.append(activity)
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(activities) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let saved = try? JSONDecoder().decode([Activity].self, from: data)
        else { return }

        activities = saved
    }
}

