import AppKit
import SwiftUI

@main
struct LowKeyApp {
    @MainActor static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }
}

@MainActor
private final class AppDelegate: NSObject, NSApplicationDelegate {
    private var item: NSStatusItem?
    private let popover = NSPopover()
    private var controller: DictationController?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let controller = DictationController()
        self.controller = controller
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: MenuView(controller: controller) { [weak self] in
            self?.showSettings()
        })
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "LowKey dictation")
        item.button?.toolTip = "LowKey"
        item.button?.target = self
        item.button?.action = #selector(showMenu)
        self.item = item
    }

    @objc private func showMenu() {
        guard let button = item?.button else { return }
        if popover.isShown { popover.close(); return }
        controller?.refreshSetup()
        let anchor = button.bounds
        popover.show(relativeTo: anchor, of: button, preferredEdge: .minY)
        // Refresh the anchor after AppKit has laid out the popover window.
        popover.positioningRect = anchor
    }

    private func showSettings() {
        guard let controller else { return }
        popover.close()
        controller.refreshSetup()
        if settingsWindow == nil {
            let content = NSHostingController(rootView: SettingsView(controller: controller))
            let window = NSWindow(contentViewController: content)
            window.styleMask = [.titled, .closable]
            window.title = "LowKey Settings"
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }
        NSApp.activate()
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    func applicationDidBecomeActive(_ notification: Notification) { controller?.refreshSetup() }

    func applicationWillTerminate(_ notification: Notification) { controller?.stop() }
}

private struct MenuView: View {
    @ObservedObject var controller: DictationController
    let openSettings: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("LowKey", systemImage: "waveform").font(.headline)
            HStack {
                Text(controller.selectedModel.name).font(.subheadline)
                Spacer()
                if controller.installingModel != nil {
                    ProgressView().controlSize(.small).accessibilityLabel("Preparing speech model")
                } else if controller.modelInstalled {
                    Label("Installed", systemImage: "checkmark.circle").foregroundStyle(.secondary)
                } else {
                    Text("Download needed").foregroundStyle(.secondary)
                }
            }
            if !controller.micAllowed {
                Button("Enable Microphone…") { controller.enableMicrophone() }
            }
            if !controller.hotkeyReady {
                Button("Enable Accessibility…") { controller.enableHotkey() }
            }
            if controller.modelInstalled && controller.micAllowed && controller.hotkeyReady {
                Text(controller.mode == .hold
                     ? "Hold \(controller.key.rawValue) to dictate. Release to insert."
                     : "Tap \(controller.key.rawValue) to start, then tap again to insert.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            if !controller.message.isEmpty {
                Text(controller.message).font(.callout).fixedSize(horizontal: false, vertical: true)
            }
            Divider()
            HStack {
                Button("Settings…", action: openSettings)
                    .keyboardShortcut(",", modifiers: .command)
                Spacer()
                Button("Quit LowKey") { NSApp.terminate(nil) }.keyboardShortcut("q")
            }
        }.padding(16).frame(width: 310)
    }
}
