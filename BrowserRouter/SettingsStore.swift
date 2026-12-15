import Foundation
import Observation

@Observable
final class SettingsStore {
    static let shared = SettingsStore()

    private static let key = "routingRules"
    private static let fallbackKey = "fallbackBrowser"

    var rules: [RoutingRule] {
        didSet { save() }
    }

    /// Opens links that match no rule, or whose rule points to a browser that isn't installed.
    var fallbackBrowser: Browser {
        didSet { UserDefaults.standard.set(fallbackBrowser.bundleID, forKey: Self.fallbackKey) }
    }

    private init() {
        fallbackBrowser = UserDefaults.standard.string(forKey: Self.fallbackKey)
            .map(Browser.init(bundleID:)) ?? .safari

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
