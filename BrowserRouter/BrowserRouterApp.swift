import SwiftUI
import AppKit

@main
struct BrowserRouterApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Window("Browser Router", id: "main") {
            ContentView()
        }
        .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        // Registered before launch completes so the URL that launched the app
        // (cold start) is delivered here too, not only URLs received while running.
        NSAppleEventManager.shared().setEventHandler(
            self,
            andSelector: #selector(handleGetURL(_:withReplyEvent:)),
            forEventClass: AEEventClass(kInternetEventClass),
            andEventID: AEEventID(kAEGetURL)
        )
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Launched only to route a link: stay out of the way of the target browser.
        if notification.userInfo?[NSApplication.launchIsDefaultUserInfoKey] as? Bool == false {
            NSApp.hide(nil)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    /// One Apple event per clicked link; each is routed independently.
    @objc private func handleGetURL(_ event: NSAppleEventDescriptor, withReplyEvent reply: NSAppleEventDescriptor) {
        guard let string = event.paramDescriptor(forKeyword: keyDirectObject)?.stringValue,
              let url = URL(string: string)
        else { return }
        route(url)
    }

    /// Fallback path for URLs / HTML files delivered through the standard open mechanism.
    func application(_ application: NSApplication, open urls: [URL]) {
        urls.forEach(route)
    }

    private func route(_ url: URL) {
        let store = SettingsStore.shared
        let browser = URLRouter.browser(for: url, rules: store.rules, fallback: store.fallbackBrowser)
        BrowserLauncher.open(url, in: browser, fallback: store.fallbackBrowser)
    }
}
