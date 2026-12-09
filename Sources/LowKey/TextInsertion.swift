import AppKit
import ApplicationServices
import Carbon

@MainActor
struct InsertionTarget {
    enum Focus {
        case text(AXUIElement)
        case window(AXUIElement, title: String)
    }

    let pid: pid_t
    let focus: Focus

    static func current(in app: NSRunningApplication? = NSWorkspace.shared.frontmostApplication) -> Self? {
        guard let app else { return nil }
        let application = accessibilityElement(for: app)
        var value: CFTypeRef?
        let status = AXUIElementCopyAttributeValue(application, kAXFocusedUIElementAttribute as CFString, &value)
        if status == .noValue, supportsWindowFocus(app.bundleIdentifier) {
            return focusedWindow(in: application, pid: app.processIdentifier)
        }
        guard status == .success,
              let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        let element = value as! AXUIElement
        let role = string(kAXRoleAttribute, on: element)
        // Static documents can expose a text selection too. Only paste into a text
        // control or a custom accessibility element advertising editable text.
        let isTextControl = [kAXTextFieldRole, kAXTextAreaRole, kAXComboBoxRole].contains(role)
        if !isTextControl {
            var writable = DarwinBoolean(false)
            guard AXUIElementIsAttributeSettable(element, kAXSelectedTextAttribute as CFString, &writable) == .success,
                  writable.boolValue else { return nil }
        }
        var enabled: CFTypeRef?
        if AXUIElementCopyAttributeValue(element, kAXEnabledAttribute as CFString, &enabled) == .success,
           enabled as? Bool == false { return nil }
        return Self(pid: app.processIdentifier, focus: .text(element))
    }

    // These apps can accept paste in a focused editor while exposing only the window to AX.
    private static func supportsWindowFocus(_ bundleIdentifier: String?) -> Bool {
        switch bundleIdentifier {
        case "com.microsoft.VSCode", "com.microsoft.VSCodeInsiders", "com.openai.codex", "com.openai.chat": true
        default: false
        }
    }

    private static func focusedWindow(in application: AXUIElement, pid: pid_t) -> Self? {
        guard let window = element(kAXFocusedWindowAttribute, on: application),
              string(kAXSubroleAttribute, on: window) == kAXStandardWindowSubrole,
              let title = string(kAXTitleAttribute, on: window), !title.isEmpty else { return nil }
        return Self(pid: pid, focus: .window(window, title: title))
    }

    static func focusedWindowTitle(in app: NSRunningApplication?) -> String? {
        guard let app, let window = element(kAXFocusedWindowAttribute, on: accessibilityElement(for: app)) else { return nil }
        return string(kAXTitleAttribute, on: window)
    }

    var windowTitle: String? {
        switch focus {
        case .window(_, let title): return title
        case .text(let field):
            guard let window = Self.element(kAXWindowAttribute, on: field) else { return nil }
            return Self.string(kAXTitleAttribute, on: window)
        }
    }

    func matches(_ current: Self) -> Bool {
        guard pid == current.pid else { return false }
        switch (focus, current.focus) {
        case let (.text(original), .text(current)):
            return CFEqual(original, current)
        case let (.window(original, title), .window(current, currentTitle)):
            return CFEqual(original, current) && title == currentTitle
        default:
            return false
        }
    }

    var canPostPaste: Bool {
        if case .text(let element) = focus {
            return Self.string(kAXSubroleAttribute, on: element) != kAXSecureTextFieldSubrole
        }
        return true
    }

    private static func string(_ attribute: String, on element: AXUIElement) -> String? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success else { return nil }
        return value as? String
    }

    private static func element(_ attribute: String, on element: AXUIElement) -> AXUIElement? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return (value as! AXUIElement)
    }

    private static func accessibilityElement(for app: NSRunningApplication) -> AXUIElement {
        let application = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(application, 0.15)
        return application
    }

    func insertDirectly(_ text: String) -> Bool {
        guard case .text(let element) = focus else { return false }
        return AXUIElementSetAttributeValue(element, kAXSelectedTextAttribute as CFString, text as CFString) == .success
    }
}

@MainActor
protocol Clipboard: AnyObject {
    var pasteboardItems: [NSPasteboardItem]? { get }
    var changeCount: Int { get }
    @discardableResult func clearContents() -> Int
    @discardableResult func writeObjects(_ objects: [any NSPasteboardWriting]) -> Bool
    @discardableResult func setString(_ string: String, forType type: NSPasteboard.PasteboardType) -> Bool
}

extension NSPasteboard: Clipboard {}

@MainActor
final class TextInsertion {
    enum Result { case pasted, copied }

    private let board: any Clipboard
    private var pending: (count: Int, items: [NSPasteboardItem])?
    init(board: any Clipboard = NSPasteboard.general) { self.board = board }

    // Materialize every representation before taking ownership of the pasteboard.
    func snapshot() -> [NSPasteboardItem]? {
        var saved: [NSPasteboardItem] = []
        for item in board.pasteboardItems ?? [] {
            let copy = NSPasteboardItem()
            for type in item.types {
                guard let data = item.data(forType: type), copy.setData(data, forType: type) else { return nil }
            }
            saved.append(copy)
        }
        return saved
    }

    func restore() {
        guard let pending else { return }
        self.pending = nil
        guard board.changeCount == pending.count else { return }
        board.clearContents()
        if !pending.items.isEmpty { board.writeObjects(pending.items) }
    }

    func temporarilyWrite(_ text: String) throws -> Bool {
        restore()
        let count = board.changeCount
        guard let saved = snapshot(), board.changeCount == count else { return false }
        board.clearContents()
        guard board.setString(text, forType: .string) else {
            if !saved.isEmpty { board.writeObjects(saved) }
            throw DictationError.clipboard
        }
        pending = (board.changeCount, saved)
        return true
    }

    func insert(_ text: String, at original: InsertionTarget?) throws -> Result {
        restore()
        if AXIsProcessTrusted(), let original, let current = InsertionTarget.current(), original.matches(current) {
            if current.canPostPaste,
               let source = CGEventSource(stateID: .privateState),
               let down = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: true),
               let up = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: false),
               try temporarilyWrite(text) {
                down.flags = .maskCommand
                up.flags = .maskCommand
                down.postToPid(current.pid)
                up.postToPid(current.pid)
                let count = board.changeCount
                Task {
                    try? await Task.sleep(for: .milliseconds(150))
                    if pending?.count == count { restore() }
                }
                return .pasted
            }
            if current.insertDirectly(text) { return .pasted }
        }
        board.clearContents()
        guard board.setString(text, forType: .string) else { throw DictationError.clipboard }
        return .copied
    }
}
