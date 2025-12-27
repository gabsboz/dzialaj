import Foundation
import Combine

class ActivityStore: ObservableObject {
    @Published var activities: [Activity] = [] {
        didSet {
            save()
        }
    }

    private let key = "activities"
    private let cloudStore = NSUbiquitousKeyValueStore.default

    init() {
        cloudStore.synchronize()
        load()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(icloudDidChange),
            name: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: cloudStore
        )
    }

    func add(_ activity: Activity) {
        activities.append(activity)
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(activities) else { return }
        UserDefaults.standard.set(data, forKey: key)
        cloudStore.set(data, forKey: key)
        cloudStore.synchronize()
    }

    private func load() {
        if let data = cloudStore.data(forKey: key),
           let saved = try? JSONDecoder().decode([Activity].self, from: data) {
            activities = saved
            return
        }

        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([Activity].self, from: data) {
            activities = saved
        }
    }

    @objc private func icloudDidChange(_ notification: Notification) {
        DispatchQueue.main.async {
            self.load()
        }
    }
}
