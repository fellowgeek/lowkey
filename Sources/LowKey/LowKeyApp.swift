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
private final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var item: NSStatusItem?
    private var controller: DictationController?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        controller = DictationController()
        let menu = NSMenu(title: "LowKey")
        menu.autoenablesItems = false
        menu.delegate = self
        menuNeedsUpdate(menu)
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "LowKey dictation")
        item.button?.toolTip = "LowKey"
        item.menu = menu
        self.item = item
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        guard let controller else { return }
        controller.refreshSetup()
        menu.removeAllItems()

        let settings = actionItem("Settings…", action: #selector(showSettings), shortcut: ",")
        settings.image = NSImage(systemSymbolName: "gearshape", accessibilityDescription: nil)
        menu.addItem(settings)
        menu.addItem(.separator())

        if let installing = controller.installingModel {
            menu.addItem(statusItem("Preparing \(installing.accuracy.lowercased()) accuracy…"))
        } else {
            let modelStatus = controller.modelInstalled ? "Installed" : "Download needed"
            menu.addItem(statusItem("\(controller.selectedModel.accuracy) accuracy · \(modelStatus)"))
        }
        if !controller.micAllowed {
            menu.addItem(actionItem("Enable Microphone…", action: #selector(enableMicrophone)))
        }
        if !controller.hotkeyReady {
            menu.addItem(actionItem("Enable Accessibility…", action: #selector(enableAccessibility)))
        }
        if controller.modelInstalled && controller.micAllowed && controller.hotkeyReady {
            let shortcut = controller.key.rawValue
            menu.addItem(statusItem(controller.mode == .hold
                                     ? "Hold \(shortcut) to dictate"
                                     : "Tap \(shortcut) to start or stop"))
        }
        if !controller.message.isEmpty { menu.addItem(statusItem(controller.message)) }

        menu.addItem(.separator())
        menu.addItem(actionItem("Quit LowKey", action: #selector(quit), shortcut: "q"))
    }

    private func actionItem(_ title: String, action: Selector, shortcut: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: shortcut)
        item.target = self
        return item
    }

    private func statusItem(_ title: String) -> NSMenuItem {
        let title = title.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        let label = title.count > 58 ? String(title.prefix(57)) + "…" : title
        let item = NSMenuItem(title: label, action: nil, keyEquivalent: "")
        item.isEnabled = false
        if label != title { item.toolTip = title }
        return item
    }

    @objc private func enableMicrophone() { controller?.enableMicrophone() }
    @objc private func enableAccessibility() { controller?.enableHotkey() }
    @objc private func quit() { NSApp.terminate(nil) }

    @objc private func showSettings() {
        guard let controller else { return }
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
