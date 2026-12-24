import Foundation

enum URLRouter {
    /// Returns the browser of the first matching rule (rules are checked top to bottom),
    /// or `fallback` when nothing matches.
    static func browser(for url: URL, rules: [RoutingRule], fallback: Browser) -> Browser {
        rules.first { matches(url.absoluteString, prefix: $0.prefix) }?.browser ?? fallback
    }

    /// Case-insensitive prefix match with URL boundary handling.
    ///
    /// - `https://google.com` matches `https://google.com`, `https://google.com/search`,
    ///   `https://google.com?q=1`, `https://google.com:8080`.
    /// - `https://google.com` does NOT match `https://google.com.vn` or `https://google.com.evil.com`.
    /// - A prefix without a scheme (e.g. `google.com`) matches both http and https.
    /// - A prefix ending in a separator (`/`, `?`, `=`, ...) is a plain prefix match.
    /// - An empty path equals `/`: `https://github.com/` also matches `https://github.com`.
    /// - A user name or password before the host is ignored, so `https://google.com:x@evil.com`
    ///   is matched as `evil.com`.
    /// - A host starting with `*.` (e.g. `*.google.com`, `https://*.google.com/maps`) matches
    ///   that domain and all of its subdomains: `google.com`, `mail.google.com`, `a.b.google.com`,
    ///   but not `notgoogle.com` or `google.com.evil.com`.
    static func matches(_ urlString: String, prefix rawPrefix: String) -> Bool {
        var pattern = rawPrefix.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !pattern.isEmpty else { return false }

        var candidate = urlString.lowercased()
        if let range = pattern.range(of: "://") {
            // The pattern names a scheme: the URL must use the same one.
            let scheme = pattern[..<range.upperBound]
            guard candidate.hasPrefix(scheme) else { return false }
            candidate.removeFirst(scheme.count)
            pattern.removeFirst(scheme.count)
        } else if let range = candidate.range(of: "://") {
            candidate = String(candidate[range.upperBound...])
        }

        if !pattern.isEmpty {
            pattern = removingUserInfo(pattern)
            guard !pattern.isEmpty else { return false }
        }
        pattern = addingRootPath(pattern, atEnd: false)
        candidate = addingRootPath(removingUserInfo(candidate), atEnd: true)

        guard pattern.hasPrefix("*.") else {
            return hasBoundedPrefix(candidate, pattern)
        }

        // Wildcard subdomain: compare hosts, then match the rest (port, path, query) as a prefix.
        let patternRest = pattern.dropFirst(2)
        let baseHost = patternRest.prefix { !hostTerminators.contains($0) }
        let patternTail = String(patternRest.dropFirst(baseHost.count))
        guard !baseHost.isEmpty else { return false }

        let host = candidate.prefix { !hostTerminators.contains($0) }
        guard host == baseHost || host.hasSuffix("." + baseHost) else { return false }
        return hasBoundedPrefix(String(candidate.dropFirst(host.count)), patternTail)
    }

    private static let hostTerminators: Set<Character> = ["/", "?", "#", ":"]
    private static let authorityTerminators: Set<Character> = ["/", "?", "#"]

    /// Drops `user:password@` from a URL without its scheme.
    private static func removingUserInfo(_ string: String) -> String {
        let authority = string.prefix { !authorityTerminators.contains($0) }
        guard let atSign = authority.lastIndex(of: "@") else { return string }
        return String(string[string.index(after: atSign)...])
    }

    /// Writes an empty path as `/`: `host?q` becomes `host/?q`, and `host` becomes `host/`
    /// if `atEnd` is true. Rules pass false, because `host` must still match `host:8080`.
    private static func addingRootPath(_ string: String, atEnd: Bool) -> String {
        let authority = string.prefix { !authorityTerminators.contains($0) }
        guard !authority.isEmpty else { return string }
        let rest = string.dropFirst(authority.count)
        guard rest.isEmpty ? atEnd : rest.first != "/" else { return string }
        return authority + "/" + rest
    }

    /// `candidate` starts with `prefix`, and the prefix ends at a URL component boundary.
    private static func hasBoundedPrefix(_ candidate: String, _ prefix: String) -> Bool {
        guard !prefix.isEmpty else { return true }
        guard candidate.hasPrefix(prefix) else { return false }
        guard candidate.count > prefix.count else { return true }

        // Prefix already ends at a separator: no boundary check needed.
        if let last = prefix.last, !(last.isLetter || last.isNumber || last == "-" || last == "_") {
            return true
        }

        // Otherwise the next character must start a new URL component.
        let next = candidate[candidate.index(candidate.startIndex, offsetBy: prefix.count)]
        return hostTerminators.contains(next)
    }
}
