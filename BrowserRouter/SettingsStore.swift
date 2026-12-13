import Foundation
import Observation

@Observable
final class SettingsStore {
    static let shared = SettingsStore()

    private static let key = "routingRules"

    var rules: [RoutingRule] {
        didSet { save() }
    }

    private init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode([RoutingRule].self, from: data) {
            rules = saved
        } else {
            rules = []
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(rules) {
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }
}
