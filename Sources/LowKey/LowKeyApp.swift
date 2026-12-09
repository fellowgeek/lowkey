import AppKit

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
    private var controller: DictationController?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        controller = DictationController()
        let menu = NSMenu(title: "LowKey")
        menu.autoenablesItems = false
        let settings = actionItem("Settings…", action: #selector(showSettings), shortcut: ",")
        settings.image = NSImage(systemSymbolName: "gearshape", accessibilityDescription: nil)
        menu.addItem(settings)
        menu.addItem(.separator())
        menu.addItem(actionItem("Quit LowKey", action: #selector(quit), shortcut: "q"))
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "LowKey dictation")
        item.button?.toolTip = "LowKey"
        item.menu = menu
        self.item = item
    }

    private func actionItem(_ title: String, action: Selector, shortcut: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: shortcut)
        item.target = self
        return item
    }

    @objc private func quit() { NSApp.terminate(nil) }

    @objc private func showSettings() {
        guard let controller else { return }
        controller.refreshSetup()
        if settingsWindow == nil {
            let window = NSWindow(contentViewController: SettingsTabs(controller: controller))
            window.styleMask = [.titled, .closable, .resizable]
            window.toolbarStyle = .preference
            window.contentMinSize = NSSize(width: 510, height: 370)
            window.setContentSize(NSSize(width: 580, height: 480))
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
