import AppKit
import Carbon
import IOKit.hidsystem

struct ProfileShortcut {
    static let displayName = "Control + Shift + Space"
    static let spokenName = "Control Shift Space"
    enum Match { case cycle, consume }
    private var isDown = false

    mutating func match(_ type: CGEventType, code: Int, flags: CGEventFlags, repeatKey: Bool) -> Match? {
        guard code == kVK_Space else { return nil }
        if type == .keyUp {
            defer { isDown = false }
            return isDown ? .consume : nil
        }
        guard type == .keyDown else { return nil }
        if repeatKey { return isDown ? .consume : nil }
        let modifiers: CGEventFlags = [.maskControl, .maskShift, .maskCommand, .maskAlternate, .maskSecondaryFn]
        isDown = flags.intersection(modifiers) == [.maskControl, .maskShift]
        return isDown ? .cycle : nil
    }
}

@MainActor
final class HotkeyMonitor {
    var key: TriggerKey = .rightOption
    var mode: TriggerMode = .hold
    var isActive: () -> Bool = { false }
    var onAction: (TriggerGesture.Action) -> Void = { _ in }
    private var gesture = TriggerGesture()
    private var profileShortcut = ProfileShortcut()
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?

    func reset() { gesture = TriggerGesture() }

    @discardableResult
    func install() -> Bool {
        if let tap { return CGEvent.tapIsEnabled(tap: tap) }
        let mask = [CGEventType.flagsChanged, .keyDown, .keyUp].reduce(CGEventMask(0)) { $0 | (1 << $1.rawValue) }
        guard let port = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                                           options: .defaultTap, eventsOfInterest: mask, callback: { _, type, event, context in
            guard let context else { return Unmanaged.passUnretained(event) }
            let monitor = Unmanaged<HotkeyMonitor>.fromOpaque(context).takeUnretainedValue()
            // This tap's only source is installed on the main run loop.
            let code = Int(event.getIntegerValueField(.keyboardEventKeycode))
            let flags = event.flags
            let time = Double(event.timestamp) / 1_000_000_000
            let repeatKey = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
            let consume = MainActor.assumeIsolated { monitor.handle(type, code: code, flags: flags, time: time, repeatKey: repeatKey) }
            return consume ? nil : Unmanaged.passUnretained(event)
        }, userInfo: Unmanaged.passUnretained(self).toOpaque()) else { return false }
        let source = CFMachPortCreateRunLoopSource(nil, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        self.source = source
        tap = port
        CGEvent.tapEnable(tap: port, enable: true)
        return true
    }

    private func handle(_ type: CGEventType, code: Int, flags: CGEventFlags, time: TimeInterval, repeatKey: Bool) -> Bool {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            reset()
            profileShortcut = ProfileShortcut()
            onAction(.cancel)
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return false
        }
        if let match = profileShortcut.match(type, code: code, flags: flags, repeatKey: repeatKey) {
            if match == .cycle { onAction(.nextProfile) }
            return true
        }
        guard type != .keyUp else { return false }
        if type == .keyDown, code == kVK_Escape, isActive() {
            reset()
            onAction(.cancel)
            return true
        }
        let triggerCode = key == .rightOption ? kVK_RightOption : kVK_Function
        let action: TriggerGesture.Action?
        if type == .flagsChanged, code == triggerCode {
            let down = key == .rightOption
                ? flags.rawValue & UInt64(NX_DEVICERALTKEYMASK) != 0
                : flags.contains(.maskSecondaryFn)
            if down {
                var otherFlags: CGEventFlags = [.maskCommand, .maskControl, .maskShift]
                otherFlags.insert(key == .rightOption ? .maskSecondaryFn : .maskAlternate)
                guard flags.intersection(otherFlags).isEmpty else { return false }
                action = gesture.press(at: time, mode: mode)
            } else {
                action = gesture.release(at: time, mode: mode)
            }
        } else {
            action = gesture.chord(mode: mode)
        }
        if let action { onAction(action) }
        return false
    }

    func stop() {
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let tap { CFMachPortInvalidate(tap) }
        source = nil
        tap = nil
        profileShortcut = ProfileShortcut()
        reset()
    }
}
