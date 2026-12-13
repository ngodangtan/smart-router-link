#if DEBUG
import SwiftUI
import AppKit

/// Debug-only tool: runs the project's build.sh to produce a release .app in dist/.
/// Compiled out of release builds entirely.
@MainActor
@Observable
final class ReleaseBuilder {
    enum State: Equatable {
        case idle, running, succeeded
        case failed(Int32)
    }

    private(set) var state: State = .idle
    private(set) var log = ""

    /// The project folder, found from this source file's path at compile time
    /// (<project>/BrowserRouter/ReleaseBuildPanel.swift). Valid on the Mac that built the app.
    static let projectRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()

    static let distURL = projectRoot.appending(path: "dist")

    func start() {
        guard state != .running else { return }
        let script = Self.projectRoot.appending(path: "build.sh")
        guard FileManager.default.isExecutableFile(atPath: script.path) else {
            log = "build.sh not found at \(script.path)"
            state = .failed(-1)
            return
        }

        log = ""
        state = .running

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/bash")
        process.arguments = [script.path]
        process.currentDirectoryURL = Self.projectRoot
        process.environment = Self.buildEnvironment()

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        let reader = pipe.fileHandleForReading

        reader.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            guard !data.isEmpty else { return }
            let text = String(decoding: data, as: UTF8.self)
            Task { @MainActor in self?.log += text }
        }

        process.terminationHandler = { [weak self] finished in
            reader.readabilityHandler = nil
            let rest = String(decoding: reader.readDataToEndOfFile(), as: UTF8.self)
            let status = finished.terminationStatus
            Task { @MainActor in
                self?.log += rest
                self?.state = status == 0 ? .succeeded : .failed(status)
            }
        }

        do {
            try process.run()
        } catch {
            reader.readabilityHandler = nil
            log = "Could not start build.sh: \(error.localizedDescription)"
            state = .failed(-1)
        }
    }

    /// A clean environment: the app's own one (when launched from Xcode) carries DYLD_* and
    /// Xcode variables that can confuse xcodebuild. Signing variables are passed through.
    private static func buildEnvironment() -> [String: String] {
        let current = ProcessInfo.processInfo.environment
        var environment = ["PATH": "/usr/bin:/bin:/usr/sbin:/sbin"]
        for key in ["HOME", "USER", "LOGNAME", "TMPDIR", "LANG", "SIGN_IDENTITY", "NOTARY_PROFILE"] {
            environment[key] = current[key]
        }
        return environment
    }
}

struct ReleaseBuildPanel: View {
    @State private var builder = ReleaseBuilder()
    @State private var isShowingLog = false

    var body: some View {
        GroupBox {
            HStack(spacing: 10) {
                Text("DEBUG")
                    .font(.caption2.bold())
                    .foregroundStyle(.orange)
                status
                Spacer()
                if !builder.log.isEmpty {
                    Button("Log") { isShowingLog = true }
                }
                if builder.state == .succeeded {
                    Button("Show in Finder") {
                        NSWorkspace.shared.open(ReleaseBuilder.distURL)
                    }
                }
                Button("Build Release", systemImage: "shippingbox", action: builder.start)
                    .disabled(builder.state == .running)
            }
            .padding(4)
        }
        .sheet(isPresented: $isShowingLog) {
            BuildLogSheet(log: builder.log)
        }
    }

    @ViewBuilder
    private var status: some View {
        switch builder.state {
        case .idle:
            Text("Build a release .app into dist/")
                .foregroundStyle(.secondary)
        case .running:
            ProgressView().controlSize(.small)
            Text("Building…")
        case .succeeded:
            Label("Built dist/Browser Router.app", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
        case .failed(let status):
            Label("Build failed (exit \(status))", systemImage: "xmark.octagon.fill")
                .foregroundStyle(.red)
        }
    }
}

private struct BuildLogSheet: View {
    let log: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .trailing, spacing: 12) {
            ScrollView {
                Text(log)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
            }
            .background(.background.secondary)
            Button("Close") { dismiss() }
                .keyboardShortcut(.defaultAction)
        }
        .padding()
        .frame(width: 640, height: 420)
    }
}
#endif
