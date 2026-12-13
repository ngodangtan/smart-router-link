import Foundation

struct RoutingRule: Identifiable, Codable, Hashable {
    var id = UUID()
    var prefix: String
    var browser: Browser
}
