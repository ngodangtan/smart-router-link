import Foundation

enum URLRouter {
    /// Returns the browser of the first matching rule, or Safari when nothing matches.
    static func browser(for url: URL, rules: [RoutingRule]) -> Browser {
        rules.first { matches(url.absoluteString, prefix: $0.prefix) }?.browser ?? .safari
    }

    /// Case-insensitive prefix match with URL boundary handling.
    ///
    /// - `https://google.com` matches `https://google.com`, `https://google.com/search`,
    ///   `https://google.com?q=1`, `https://google.com:8080`.
    /// - `https://google.com` does NOT match `https://google.com.vn` or `https://google.com.evil.com`.
    /// - A prefix without a scheme (e.g. `google.com`) matches both http and https.
    /// - A prefix ending in a separator (`/`, `?`, `=`, ...) is a plain prefix match.
    static func matches(_ urlString: String, prefix rawPrefix: String) -> Bool {
        let prefix = rawPrefix.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !prefix.isEmpty else { return false }

        var candidate = urlString.lowercased()
        if !prefix.contains("://"), let range = candidate.range(of: "://") {
            candidate = String(candidate[range.upperBound...])
        }

        guard candidate.hasPrefix(prefix) else { return false }
        guard candidate.count > prefix.count else { return true }

        // Prefix already ends at a separator: no boundary check needed.
        if let last = prefix.last, !(last.isLetter || last.isNumber || last == "-" || last == "_") {
            return true
        }

        // Otherwise the next character must start a new URL component.
        let next = candidate[candidate.index(candidate.startIndex, offsetBy: prefix.count)]
        return "/?#:".contains(next)
    }
}
