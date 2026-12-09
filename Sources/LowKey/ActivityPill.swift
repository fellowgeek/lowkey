import AppKit
import QuartzCore
import SwiftUI

enum Activity: Equatable {
    case idle, listening, processing, cleaning, done, copied, error

    var isProcessing: Bool { self == .processing || self == .cleaning }
    var isBusy: Bool { self == .listening || isProcessing }

    var status: String {
        switch self {
        case .listening: "Listening"
        case .processing: "Transcribing…"
        case .cleaning: "Cleaning up…"
        default: ""
        }
    }
}

@MainActor
final class PillState: ObservableObject {
    static let previewSize = CGSize(width: 368, height: 82)

    @Published var activity = Activity.idle
    @Published var level: CGFloat = 0
    @Published var transcript = ""
    @Published var title = ""
    @Published var profileNotice: ProfileSelection?

    var hasTranscript: Bool { activity.isBusy && !transcript.isEmpty }

    var size: CGSize {
        if hasTranscript { return Self.previewSize }
        if profileNotice != nil {
            switch activity {
            case .idle: return CGSize(width: 156, height: 34)
            case .error: return CGSize(width: Self.previewSize.width, height: 40)
            default: return CGSize(width: 250, height: 36)
            }
        }
        switch activity {
        case .processing, .cleaning, .copied: return CGSize(width: 156, height: 34)
        case .error: return CGSize(width: 244, height: 36)
        default: return CGSize(width: 120, height: 32)
        }
    }
}

struct PillView: View {
    static let shadowInset: CGFloat = 12
    static let panelSize = CGSize(width: PillState.previewSize.width + shadowInset * 2,
                                  height: PillState.previewSize.height + shadowInset * 2)

    @ObservedObject var state: PillState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            PillSurface(moves: (state.activity.isBusy || state.profileNotice != nil) && !reduceMotion,
                        level: state.activity == .listening ? state.level : 0)
                .padding(-PillSurface.drawingInset)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: state.level)

            Group {
                if state.hasTranscript {
                    transcriptContent
                        .transition(reduceMotion ? .identity : .asymmetric(
                            insertion: .opacity.animation(.easeIn(duration: 0.12).delay(0.12)),
                            removal: .opacity.animation(.easeOut(duration: 0.08))))
                } else {
                    HStack(spacing: 10) {
                        compactContent
                        if let profile = state.profileNotice {
                            if state.activity != .idle {
                                Rectangle().fill(.white.opacity(0.35)).frame(width: 1, height: 12)
                                    .accessibilityHidden(true)
                            }
                            profileLabel(profile)
                        }
                    }
                    .padding(.horizontal, 8)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
        }
        .frame(width: state.size.width, height: state.size.height)
        .compositingGroup()
        .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
        .animation(reduceMotion ? nil : .smooth(duration: 0.24), value: state.size)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.16), value: state.activity)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.16), value: state.profileNotice)
        .padding(.bottom, Self.shadowInset)
        .frame(width: Self.panelSize.width, height: Self.panelSize.height, alignment: .bottom)
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
    }

    private var transcriptContent: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                indicator.accessibilityHidden(true)
                Text(state.activity.status)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
                    .contentTransition(.opacity)
                if let profile = state.profileNotice {
                    Spacer()
                    profileLabel(profile)
                }
            }
            Text(state.transcript)
                .font(.system(size: 15))
                .lineLimit(2, reservesSpace: true)
                .truncationMode(.head)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentTransition(.opacity)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.14), value: state.transcript)
        }
        .padding(.horizontal, 15)
        .accessibilityElement(children: .combine)
    }

    private func profileLabel(_ profile: ProfileSelection) -> some View {
        Label(profile.title, systemImage: profile.symbol)
            .font(.system(size: 12, weight: .medium))
            .fixedSize()
            .accessibilityLabel("\(profile.title) profile")
    }

    @ViewBuilder private var compactContent: some View {
        switch state.activity {
        case .listening:
            indicator
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(state.activity.status)
        case .processing, .cleaning:
            Label { Text(state.activity.status) } icon: { indicator }
                .font(.system(size: 12, weight: .medium))
        case .done:
            Image(systemName: "checkmark").foregroundStyle(.green)
                .accessibilityLabel("Dictation inserted")
        case .copied:
            Label("Copied to clipboard", systemImage: "doc.on.clipboard")
                .font(.system(size: 11, weight: .medium))
        case .error:
            Label {
                Text(state.title).font(.system(size: 12, weight: .medium))
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.yellow)
            }
            .padding(.horizontal, 10)
        case .idle: EmptyView()
        }
    }

    @ViewBuilder private var indicator: some View {
        if state.activity == .listening {
            HStack(spacing: 3) {
                ForEach(0..<5) { index in
                    let weight = CGFloat(3 - abs(2 - index)) / 3
                    Capsule().fill(.white).frame(width: 2, height: 3 + weight * (3 + state.level * 8))
                }
            }
            .frame(height: 14)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: state.level)
        } else {
            ProgressView().controlSize(.mini).frame(width: 14, height: 14)
                .accessibilityHidden(true)
                .transition(.opacity)
        }
    }
}

private final class PillPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class ActivityPill {
    let state = PillState()
    private let panel: NSPanel
    private var hideTask: Task<Void, Never>?
    private var profileTask: Task<Void, Never>?

    init() {
        panel = PillPanel(contentRect: NSRect(origin: .zero, size: PillView.panelSize),
                          styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.ignoresMouseEvents = true
        let content = NSHostingView(rootView: PillView(state: state))
        content.sizingOptions = []
        panel.contentView = content
    }

    func show(_ activity: Activity, title: String = "") {
        guard activity != .idle || profileTask != nil else { hide(); return }
        if profileTask == nil { state.profileNotice = nil }
        state.title = title
        state.activity = activity
        if !activity.isBusy { state.transcript = "" }
        present()
    }

    func showProfile(_ profile: ProfileSelection) {
        if hideTask != nil { state.activity = .idle }
        state.profileNotice = profile
        present()
        AccessibilityNotification.Announcement("\(profile.title) profile").post()
        profileTask?.cancel()
        profileTask = Task { [weak self] in
            do { try await Task.sleep(for: .seconds(1.5)) } catch { return }
            guard let self else { return }
            profileTask = nil
            if state.activity == .idle { hide() } else { state.profileNotice = nil }
        }
    }

    private func present() {
        let wasHiding = hideTask != nil
        hideTask?.cancel()
        hideTask = nil
        if wasHiding { state.level = 0 }
        let isOpening = !panel.isVisible
        let reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        if isOpening {
            let screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main
            if let frame = screen?.visibleFrame {
                panel.setFrameOrigin(NSPoint(x: frame.midX - PillView.panelSize.width / 2,
                                             y: frame.minY + 24 - PillView.shadowInset))
            }
            panel.alphaValue = reduceMotion ? 1 : 0
            panel.orderFrontRegardless()
        }
        if isOpening || wasHiding {
            if reduceMotion {
                panel.alphaValue = 1
            } else {
                fade(to: 1, duration: 0.15)
            }
        }
    }

    func showTranscript(_ text: String) {
        state.transcript = text
    }

    private func hide() {
        guard panel.isVisible, hideTask == nil else { return }
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            orderOut()
        } else {
            fade(to: 0, duration: 0.12)
            hideTask = Task { [weak self] in
                do { try await Task.sleep(for: .milliseconds(120)) } catch { return }
                self?.orderOut()
            }
        }
    }

    private func orderOut() {
        panel.orderOut(nil)
        hideTask = nil
        state.activity = .idle
        state.level = 0
        state.transcript = ""
        state.profileNotice = nil
    }

    private func fade(to alpha: CGFloat, duration: TimeInterval) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = duration
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            panel.animator().alphaValue = alpha
        }
    }
}
