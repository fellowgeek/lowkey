import AppKit
import Combine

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
    private var observations = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        let controller = DictationController()
        self.controller = controller
        let menu = NSMenu(title: "LowKey")
        menu.delegate = self
        menu.autoenablesItems = false
        let grant = actionItem("Grant Permissions…", action: #selector(showPermissionSetup))
        grant.image = NSImage(systemSymbolName: "exclamationmark.triangle", accessibilityDescription: nil)
        menu.addItem(grant)
        addProfileChoices(to: menu, controller: controller)
        menu.addItem(.separator())
        let settings = actionItem("Settings…", action: #selector(showSettings), shortcut: ",")
        settings.image = NSImage(systemSymbolName: "gearshape", accessibilityDescription: nil)
        menu.addItem(settings)
        menu.addItem(.separator())
        menu.addItem(actionItem("Quit LowKey", action: #selector(quit), shortcut: "q"))
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.menu = menu
        self.item = item

        let waveform = NSImage(systemSymbolName: "waveform", accessibilityDescription: nil)
        let warning = NSImage(systemSymbolName: "waveform.badge.exclamationmark", accessibilityDescription: nil) ?? grant.image
        controller.$permissions.sink { permissions in
            let missing = permissions.missing
            grant.isHidden = missing.isEmpty
            item.button?.image = missing.isEmpty ? waveform : warning
            let description = missing.isEmpty ? "LowKey dictation" : "LowKey needs \(missing.joined(separator: " and ")) access"
            item.button?.toolTip = description
            item.button?.setAccessibilityLabel(description)
        }.store(in: &observations)

        NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didActivateApplicationNotification)
            .receive(on: RunLoop.main)
            .sink { [weak controller] _ in controller?.refreshPermissions() }
            .store(in: &observations)
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        controller?.refreshPermissions()
    }

    private func addProfileChoices(to menu: NSMenu, controller: DictationController) {
        menu.addItem(.sectionHeader(title: "Writing Profile"))
        let choices = ProfileSelection.allCases.map { profile in
            let item = actionItem(profile.title, action: #selector(selectProfile(_:)))
            item.image = NSImage(systemSymbolName: profile.symbol, accessibilityDescription: nil)
            item.representedObject = profile
            menu.addItem(item)
            return (profile, item)
        }
        controller.$profile.sink { selected in
            for (profile, item) in choices {
                item.state = profile == selected ? .on : .off
            }
        }.store(in: &observations)
    }

    @objc private func selectProfile(_ item: NSMenuItem) {
        guard let profile = item.representedObject as? ProfileSelection else { return }
        controller?.profile = profile
    }

    private func actionItem(_ title: String, action: Selector, shortcut: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: shortcut)
        item.target = self
        return item
    }

    @objc private func quit() { NSApp.terminate(nil) }

    @objc private func showSettings() { openSettings() }
    @objc private func showPermissionSetup() { openSettings(showSetup: true) }

    private func openSettings(showSetup: Bool = false) {
        guard let controller else { return }
        controller.refreshSetup()
        if settingsWindow == nil {
            let window = NSWindow(contentViewController: SettingsTabs(controller: controller))
            window.styleMask = [.titled, .closable, .resizable]
            window.collectionBehavior.insert(.moveToActiveSpace)
            window.toolbarStyle = .preference
            window.contentMinSize = NSSize(width: 510, height: 370)
            window.setContentSize(NSSize(width: 580, height: 480))
            window.title = "LowKey Settings"
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }
        guard let window = settingsWindow else { return }
        if showSetup { (window.contentViewController as? SettingsTabs)?.showSetup() }
        // Finish tracking the status menu before asking for keyboard focus.
        DispatchQueue.main.async {
            if window.isMiniaturized { window.deminiaturize(nil) }
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            window.orderFrontRegardless()
        }
    }

    func applicationDidBecomeActive(_ notification: Notification) { controller?.refreshSetup() }

    func applicationWillTerminate(_ notification: Notification) { controller?.stop() }
}
