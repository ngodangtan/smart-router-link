import AppKit

/// A browser identified by its bundle identifier, so any installed browser can be used,
/// not only a fixed list.
struct Browser: Hashable, Identifiable, Codable {
    let bundleID: String

    var id: String { bundleID }

    init(bundleID: String) {
        self.bundleID = bundleID
    }

    static let safari = Browser(bundleID: "com.apple.Safari")

    /// Values stored by earlier versions, which saved an enum case name instead of a bundle ID.
    private static let legacyBundleIDs = [
        "safari": "com.apple.Safari",
        "chrome": "com.google.Chrome",
        "firefox": "org.mozilla.firefox",
        "edge": "com.microsoft.edgemac",
        "brave": "com.brave.Browser",
    ]

    init(from decoder: Decoder) throws {
        let value = try decoder.singleValueContainer().decode(String.self)
        bundleID = Self.legacyBundleIDs[value] ?? value
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(bundleID)
    }

    var appURL: URL? {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID)
    }

    var isInstalled: Bool { appURL != nil }

    /// Bundle IDs are case-insensitive to Launch Services, so compare the resolved app's ID.
    var isBrowserRouter: Bool {
        appURL.flatMap { Bundle(url: $0)?.bundleIdentifier } == Bundle.main.bundleIdentifier
    }

    /// The app's name as Finder shows it, or the bundle ID when it is not installed.
    var name: String {
        guard let appURL else { return bundleID }
        let displayName = FileManager.default.displayName(atPath: appURL.path)
        return displayName.hasSuffix(".app") ? String(displayName.dropLast(4)) : displayName
    }

    /// Every installed app that can open web links, except Browser Router itself, sorted by name.
    static func installed() -> [Browser] {
        let probe = URL(string: "https://example.com")!
        var seen = Set<String>()
        let browsers = NSWorkspace.shared.urlsForApplications(toOpen: probe).compactMap { appURL -> Browser? in
            guard let bundleID = Bundle(url: appURL)?.bundleIdentifier,
                  bundleID != Bundle.main.bundleIdentifier,
                  seen.insert(bundleID.lowercased()).inserted
            else { return nil }
            return Browser(bundleID: bundleID)
        }
        return browsers.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}

enum BrowserLauncher {
    /// Opens `url` in a specific browser application, or in `fallback` when that browser
    /// isn't installed. Safari is the last resort when neither is installed.
    /// Never hands the URL to the system default handler, so it can never loop back
    /// into Browser Router.
    static func open(_ url: URL, in browser: Browser, fallback: Browser) {
        // An imported settings file can name Browser Router itself: skip it like a missing browser.
        let target = [browser, fallback].first { $0.isInstalled && !$0.isBrowserRouter } ?? .safari
        guard let appURL = target.appURL else {
            NSLog("Browser Router: no browser available to open %@", url.absoluteString)
            return
        }

        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.open([url], withApplicationAt: appURL, configuration: configuration) { _, error in
            if let error {
                NSLog("Browser Router: failed to open %@ in %@: %@",
                      url.absoluteString, target.name, error.localizedDescription)
            }
        }
    }
}
