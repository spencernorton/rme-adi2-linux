import SwiftUI
import AppKit

@main struct ADI2CompanionApp: App {
    @NSApplicationDelegateAdaptor(ADI2AppDelegate.self) private var appDelegate
    @Environment(\.openWindow) private var openWindow
    @StateObject private var model = AppModel()

    var body: some Scene {
        Window("ADI-2 Companion", id: ADI2AppLinks.mainWindowID) {
            ControlView(model: model)
                .onAppear {
                    let open = openWindow
                    appDelegate.reopenMainWindow = {
                        open(id: ADI2AppLinks.mainWindowID)
                        NSApp.activate(ignoringOtherApps: true)
                    }
                    if !appDelegate.didApplyLaunchArguments {
                        appDelegate.didApplyLaunchArguments = true
                        if ProcessInfo.processInfo.arguments.contains("--demo") {
                            model.startDemo()
                        }
                    }
                }
        }
        .defaultSize(width: 1120, height: 800)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Show Main Window") {
                    reopenMainWindow()
                }
                .keyboardShortcut("n", modifiers: .command)
                Divider()
                Button("Import EQ…") {
                    reopenMainWindow()
                    model.importProfile()
                }
                .keyboardShortcut("o")
                Button("Export Profile…", action: model.exportProfile)
                    .keyboardShortcut("s", modifiers: [.command, .shift])
            }
            CommandGroup(after: .windowList) {
                Divider()
                Button("ADI-2 Companion") {
                    reopenMainWindow()
                }
                .keyboardShortcut("0", modifiers: .command)
            }
            CommandMenu("Device") {
                Button("Sync from Device", action: model.sync)
                    .keyboardShortcut("r")
                    .disabled(!model.canWrite)
                Button("Apply EQ to Both Channels", action: model.applyProfile)
                    .disabled(!model.canWrite && !model.demoMode)
                Divider()
                Button(model.demoMode ? "Leave Demo" : "Explore Demo") {
                    if model.demoMode { model.stopDemo() } else { model.startDemo() }
                }
            }
            CommandGroup(replacing: .help) {
                Link("Setup and Support", destination: ADI2AppLinks.supportURL)
                Button("Privacy Policy") { showPrivacy() }
            }
        }
    }

    private func reopenMainWindow() {
        openWindow(id: ADI2AppLinks.mainWindowID)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func showPrivacy() {
        let alert = NSAlert()
        alert.messageText = "Your audio setup stays on your Mac."
        alert.informativeText = "ADI-2 Companion collects no personal data, audio, analytics or crash telemetry. It communicates locally with the ADI-2 through CoreMIDI. EQ files are read or saved only where you choose. The app has no network capability.\n\nAn independent app, not affiliated with or endorsed by RME."
        alert.addButton(withTitle: "Done")
        alert.addButton(withTitle: "View Policy Online")
        if alert.runModal() == .alertSecondButtonReturn {
            NSWorkspace.shared.open(ADI2AppLinks.privacyURL)
        }
    }
}
