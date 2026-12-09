import Foundation

enum TriggerMode: String, CaseIterable {
    case hold = "Hold to talk"
    case toggle = "Tap to toggle"
}

enum TriggerKey: String, CaseIterable {
    case rightOption = "Right Option"
    case function = "Fn / Globe"
}

struct TriggerGesture {
    enum Action { case start, finish, cancel, nextProfile }
    private var pressedAt: TimeInterval?
    private(set) var recording = false

    mutating func press(at time: TimeInterval, mode: TriggerMode) -> Action? {
        guard pressedAt == nil else { return nil }
        pressedAt = time
        guard mode == .hold else { return nil }
        recording = true
        return .start
    }

    mutating func release(at time: TimeInterval, mode: TriggerMode) -> Action? {
        guard let start = pressedAt else { return nil }
        pressedAt = nil
        if mode == .hold {
            guard recording else { return nil }
            recording = false
            return .finish
        }
        guard time - start < 0.25 else { return nil }
        recording.toggle()
        return recording ? .start : .finish
    }

    // A modifier used as part of a shortcut must not count as a dictation gesture.
    mutating func chord(mode: TriggerMode) -> Action? {
        guard pressedAt != nil else { return nil }
        pressedAt = nil
        guard mode == .hold, recording else { return nil }
        recording = false
        return .cancel
    }
}
