import SwiftUI
import AppKit

struct ContentView: View {
    @State private var store = SettingsStore.shared
    @State private var newPrefix = ""
    @State private var newBrowser: Browser = .safari
    @State private var installedBrowsers: [Browser] = []
    @State private var isDefaultBrowser = false
    @State private var pendingImport: SettingsBackup?
    @State private var backupError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            defaultBrowserStatus
            fallbackBrowserPicker
            rulesList
            addRuleForm
            #if DEBUG
            ReleaseBuildPanel()
            #endif
        }
        .padding(20)
        .frame(minWidth: 560, minHeight: 520)
        .onAppear(perform: refresh)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refresh()
        }
        .confirmationDialog(
            "Replace your current settings?",
            isPresented: Binding(get: { pendingImport != nil }, set: { if !$0 { pendingImport = nil } }),
            presenting: pendingImport
        ) { backup in
            Button("Replace") { store.apply(backup) }
            Button("Cancel", role: .cancel) {}
        } message: { backup in
            Text("Your \(store.rules.count) rule(s) and fallback browser will be replaced with the \(backup.rules.count) rule(s) and fallback browser from the file.")
        }
        .alert(
            "Couldn't complete the action",
            isPresented: Binding(get: { backupError != nil }, set: { if !$0 { backupError = nil } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(backupError ?? "")
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Browser Router")
                    .font(.title2.bold())
                Text("Automatically open links in your preferred browser.")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Import…", systemImage: "square.and.arrow.down", action: importSettings)
                .help("Load rules and the fallback browser from a file")
            Button("Export…", systemImage: "square.and.arrow.up", action: exportSettings)
                .help("Save rules and the fallback browser to a file for another Mac")
        }
    }

    private func exportSettings() {
        do {
            _ = try SettingsBackupPanel.save(store.exportBackup())
        } catch {
            backupError = "Export failed: \(error.localizedDescription)"
        }
    }

    private func importSettings() {
        do {
            guard let backup = try SettingsBackupPanel.open() else { return }
            if store.rules.isEmpty {
                store.apply(backup)
            } else {
                pendingImport = backup
            }
        } catch let error as SettingsBackupError {
            backupError = error.localizedDescription
        } catch {
            backupError = "That file isn't a valid Browser Router settings file."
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

    private var fallbackBrowserPicker: some View {
        VStack(alignment: .leading, spacing: 4) {
            BrowserPicker(title: "Fallback browser:", selection: $store.fallbackBrowser, browsers: installedBrowsers)
                .fixedSize()
            Text("Used when no rule matches, or when a rule's browser isn't installed.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var rulesList: some View {
        VStack(alignment: .leading, spacing: 6) {
            List {
                ForEach($store.rules) { $rule in
                    RuleRow(rule: $rule, browsers: installedBrowsers) {
                        store.rules.removeAll { $0.id == rule.id }
                    }
                }
                .onMove { store.rules.move(fromOffsets: $0, toOffset: $1) }
            }
            .listStyle(.bordered(alternatesRowBackgrounds: true))
            .overlay {
                if store.rules.isEmpty {
                    Text("No rules yet. All links open in \(store.fallbackBrowser.name).")
                        .foregroundStyle(.secondary)
                }
            }

            Text("Rules are checked from top to bottom and the first match wins. Drag a rule to reorder it.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var addRuleForm: some View {
        Form {
            TextField("URL Prefix:", text: $newPrefix, prompt: Text("https://github.com or *.google.com"))
                .onSubmit(addRule)
            BrowserPicker(title: "Open with:", selection: $newBrowser, browsers: installedBrowsers)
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

    private func refresh() {
        installedBrowsers = Browser.installed()
        if !installedBrowsers.contains(newBrowser) {
            newBrowser = installedBrowsers.first { $0 != .safari } ?? .safari
        }
        refreshDefaultStatus()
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

/// One editable rule: drag handle, prefix field, browser picker and delete button.
private struct RuleRow: View {
    @Binding var rule: RoutingRule
    let browsers: [Browser]
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "line.3.horizontal")
                .foregroundStyle(.tertiary)
                .help("Drag to reorder")
            TextField("URL Prefix", text: $rule.prefix, prompt: Text("https://example.com"))
                .textFieldStyle(.roundedBorder)
                .labelsHidden()
            BrowserPicker(title: "Browser", selection: $rule.browser, browsers: browsers)
                .labelsHidden()
                .frame(width: 170)
            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .help("Delete rule")
        }
        .padding(.vertical, 2)
    }
}

/// Picker over the installed browsers. A selected browser that is no longer installed
/// stays listed (marked) so the rule keeps its value until the user changes it.
private struct BrowserPicker: View {
    let title: String
    @Binding var selection: Browser
    let browsers: [Browser]

    var body: some View {
        Picker(title, selection: $selection) {
            ForEach(browsers) { browser in
                Text(browser.name).tag(browser)
            }
            if !browsers.contains(selection) {
                Text("\(selection.name) (not installed)").tag(selection)
            }
        }
    }
}
