import SwiftUI
import AppKit

struct ContentView: View {
    @State private var store = SettingsStore.shared
    @State private var newPrefix = ""
    @State private var newBrowser: Browser = .chrome
    @State private var isDefaultBrowser = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            defaultBrowserStatus
            rulesTable
            addRuleForm
        }
        .padding(20)
        .frame(width: 520, height: 480)
        .onAppear(perform: refreshDefaultStatus)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refreshDefaultStatus()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Browser Router")
                .font(.title2.bold())
            Text("Automatically open links in your preferred browser.")
                .foregroundStyle(.secondary)
        }
    }

    private var defaultBrowserStatus: some View {
        HStack {
            Image(systemName: isDefaultBrowser ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(isDefaultBrowser ? .green : .orange)
            Text(isDefaultBrowser ? "Browser Router is your default browser." : "Browser Router is not your default browser.")
            Spacer()
            if !isDefaultBrowser {
                Button("Set as Default", action: setAsDefaultBrowser)
            }
        }
        .font(.callout)
    }

    private var rulesTable: some View {
        Table(store.rules) {
            TableColumn("URL Prefix", value: \.prefix)
            TableColumn("Browser") { rule in
                Text(rule.browser.name)
            }
            .width(140)
            TableColumn("Action") { rule in
                Button("Delete", role: .destructive) {
                    store.rules.removeAll { $0.id == rule.id }
                }
            }
            .width(70)
        }
        .overlay {
            if store.rules.isEmpty {
                Text("No rules yet. Unmatched links open in Safari.")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var addRuleForm: some View {
        Form {
            TextField("URL Prefix:", text: $newPrefix, prompt: Text("https://github.com"))
                .onSubmit(addRule)
            Picker("Open with:", selection: $newBrowser) {
                ForEach(Browser.allCases) { browser in
                    Text(browser.isInstalled ? browser.name : "\(browser.name) (not installed)")
                        .tag(browser)
                }
            }
            Button("Add Rule", systemImage: "plus", action: addRule)
                .disabled(trimmedPrefix.isEmpty)
        }
    }

    private var trimmedPrefix: String {
        newPrefix.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func addRule() {
        guard !trimmedPrefix.isEmpty else { return }
        store.rules.append(RoutingRule(prefix: trimmedPrefix, browser: newBrowser))
        newPrefix = ""
    }

    private func refreshDefaultStatus() {
        let handler = NSWorkspace.shared.urlForApplication(toOpen: URL(string: "https://example.com")!)
        isDefaultBrowser = handler.flatMap { Bundle(url: $0)?.bundleIdentifier } == Bundle.main.bundleIdentifier
    }

    private func setAsDefaultBrowser() {
        let appURL = Bundle.main.bundleURL
        // macOS asks the user to confirm the change.
        NSWorkspace.shared.setDefaultApplication(at: appURL, toOpenURLsWithScheme: "http") { _ in
            NSWorkspace.shared.setDefaultApplication(at: appURL, toOpenURLsWithScheme: "https") { _ in
                DispatchQueue.main.async(execute: refreshDefaultStatus)
            }
        }
    }
}
