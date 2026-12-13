import AppKit

enum Browser: String, Codable, CaseIterable, Identifiable {
    case safari, chrome, firefox, edge, brave

    var id: String { rawValue }

    var name: String {
        switch self {
        case .safari: "Safari"
        case .chrome: "Google Chrome"
        case .firefox: "Firefox"
        case .edge: "Microsoft Edge"
        case .brave: "Brave"
        }
    }

    var bundleID: String {
        switch self {
        case .safari: "com.apple.Safari"
        case .chrome: "com.google.Chrome"
        case .firefox: "org.mozilla.firefox"
        case .edge: "com.microsoft.edgemac"
        case .brave: "com.brave.Browser"
        }
    }

    var appURL: URL? {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID)
    }

    var isInstalled: Bool { appURL != nil }
}

enum BrowserLauncher {
    /// Opens `url` in a specific browser application. Never hands the URL to the
    /// system default handler, so it can never loop back into Browser Router.
    static func open(_ url: URL, in browser: Browser) {
        let target = browser.isInstalled ? browser : .safari
        guard let appURL = target.appURL,
              Bundle(url: appURL)?.bundleIdentifier != Bundle.main.bundleIdentifier
        else {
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
