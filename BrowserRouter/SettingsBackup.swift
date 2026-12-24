import AppKit
import UniformTypeIdentifiers

/// The file written by Export and read by Import: the fallback browser and all rules,
/// so the setup can be moved to another Mac.
struct SettingsBackup: Codable {
    static let currentVersion = 1

    var version = SettingsBackup.currentVersion
    var exportedAt = Date()
    var fallbackBrowser: Browser
    var rules: [RoutingRule]
}

enum SettingsBackupError: LocalizedError {
    case unsupportedVersion(Int)
    case invalidFile

    var errorDescription: String? {
        switch self {
        case .unsupportedVersion(let version):
            "This file was made by a newer version of Browser Router (format \(version)). Update the app to import it."
        case .invalidFile:
            "That file isn't a valid Browser Router settings file."
        }
    }
}

extension SettingsStore {
    func exportBackup() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(SettingsBackup(fallbackBrowser: fallbackBrowser, rules: rules))
    }

    static func decodeBackup(_ data: Data) throws -> SettingsBackup {
        /// Read on its own first: a newer format may not decode as today's `SettingsBackup`.
        struct Header: Decodable { let version: Int }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            let version = try decoder.decode(Header.self, from: data).version
            guard version <= SettingsBackup.currentVersion else {
                throw SettingsBackupError.unsupportedVersion(version)
            }
            return try decoder.decode(SettingsBackup.self, from: data)
        } catch is DecodingError {
            throw SettingsBackupError.invalidFile
        }
    }

    /// Replaces the current fallback browser and rules with the backup's.
    func apply(_ backup: SettingsBackup) {
        fallbackBrowser = backup.fallbackBrowser
        // Fresh IDs so a file edited by hand with duplicate IDs can't confuse the list.
        rules = backup.rules.map { RoutingRule(prefix: $0.prefix, browser: $0.browser) }
    }
}

/// Save and open panels for backup files.
enum SettingsBackupPanel {
    /// Asks where to save and writes the file. Returns false if the user cancelled.
    @MainActor
    static func save(_ data: Data) throws -> Bool {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = "Browser Router Settings.json"
        panel.message = "Export your rules and fallback browser to a file."
        guard panel.runModal() == .OK, let url = panel.url else { return false }
        try data.write(to: url, options: .atomic)
        return true
    }

    /// Asks for a backup file and reads it. Returns nil if the user cancelled.
    @MainActor
    static func open() throws -> SettingsBackup? {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.message = "Choose a Browser Router settings file to import."
        guard panel.runModal() == .OK, let url = panel.url else { return nil }
        return try SettingsStore.decodeBackup(Data(contentsOf: url))
    }
}
