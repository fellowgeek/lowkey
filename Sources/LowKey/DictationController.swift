import AppKit
import AVFoundation
import OSLog
import ServiceManagement
import SwiftUI
@preconcurrency import WhisperKit

struct DictationPermissions: Equatable {
    let microphone: Bool
    let accessibility: Bool

    var missing: [String] {
        [microphone ? nil : "Microphone", accessibility ? nil : "Accessibility"].compactMap { $0 }
    }
}

@MainActor
final class DictationController: ObservableObject {
    @Published private(set) var activity = Activity.idle
    @Published private(set) var message = ""
    @Published private(set) var installingModel: SpeechModel?
    @Published private(set) var installError: String?
    @Published private(set) var installations: [SpeechModel: SpeechModel.Installation]
    @Published private(set) var selectedModel: SpeechModel
    @Published var modelChoice: SpeechModel {
        didSet { if modelChoice != oldValue { installError = nil } }
    }
    @Published private(set) var hotkeyReady = false
    @Published private(set) var permissions = DictationPermissions(microphone: false, accessibility: false)
    @Published private(set) var loginItemStatus: SMAppService.Status = .notRegistered
    @Published private(set) var loginItemError: String?
    @Published private(set) var cleanupAvailable = false
    @Published var cleanupMode: TranscriptCleanup.Mode {
        didSet { UserDefaults.standard.set(cleanupMode.rawValue, forKey: "cleanupMode") }
    }
    @Published var cleanupPrompts: TranscriptCleanup.Prompts {
        didSet { cleanupPrompts.save(to: .standard) }
    }
    @Published var profile: ProfileSelection {
        didSet {
            guard profile != oldValue else { return }
            UserDefaults.standard.set(profile.id, forKey: "writingProfile")
            pill.showProfile(profile)
        }
    }
    @Published var showLiveTranscript: Bool {
        didSet { UserDefaults.standard.set(showLiveTranscript, forKey: "showLiveTranscript") }
    }
    @Published var audioInput: AudioInputPreference? {
        didSet { AudioInputPreference.save(audioInput, to: .standard) }
    }
    @Published var key: TriggerKey {
        didSet {
            cancel()
            monitor.key = key
            UserDefaults.standard.set(key.rawValue, forKey: "triggerKey")
        }
    }
    @Published var mode: TriggerMode {
        didSet {
            cancel()
            monitor.mode = mode
            UserDefaults.standard.set(mode.rawValue, forKey: "triggerMode")
        }
    }

    var modelInstalled: Bool { installation(of: selectedModel) == .ready }
    var canChangeModel: Bool { installingModel == nil && !activity.isBusy }

    private struct Recording {
        let processor: AudioProcessor
        let audio: RecordingAudio
        let started: ContinuousClock.Instant
        let destination: InsertionTarget?
        let cleanupMode: TranscriptCleanup.Mode
        let cleanup: TranscriptCleanup.Session?
    }

    private let logger = Logger(subsystem: "com.uberpub.LowKey", category: "Dictation")
    private let monitor = HotkeyMonitor()
    private let pill = ActivityPill()
    private let model = LocalWhisper()
    private let insertion = TextInsertion()
    private var recording: Recording?
    private var session = UUID()
    private var preview: Task<Void, Never>?
    private var work: Task<Void, Never>?
    private var dismissal: Task<Void, Never>?
    private var permissionCheck: Task<Void, Never>?
    private var failedToLoad: Set<SpeechModel> = []

    init() {
        let defaults = UserDefaults.standard
        installations = Self.readInstallations()
        let activeModel = SpeechModel.preferred(savedValue: defaults.string(forKey: "speechModel"))
        selectedModel = activeModel
        modelChoice = activeModel
        cleanupMode = defaults.string(forKey: "cleanupMode").flatMap(TranscriptCleanup.Mode.init(rawValue:)) ?? .appleIntelligence
        cleanupPrompts = TranscriptCleanup.Prompts(defaults: defaults)
        profile = ProfileSelection(storedValue: defaults.string(forKey: "writingProfile"))
        showLiveTranscript = defaults.object(forKey: "showLiveTranscript") as? Bool ?? true
        audioInput = AudioInputPreference(defaults: defaults)
        key = TriggerKey(rawValue: defaults.string(forKey: "triggerKey") ?? "") ?? .rightOption
        mode = TriggerMode(rawValue: defaults.string(forKey: "triggerMode") ?? "") ?? .hold
        monitor.key = key
        monitor.mode = mode
        monitor.isActive = { [weak self] in self?.activity.isBusy ?? false }
        monitor.onAction = { [weak self] action in
            // Return promptly from the event tap, especially during audio engine startup.
            if action == .cancel, self?.activity.isProcessing == true {
                self?.cancel()
            } else {
                DispatchQueue.main.async { self?.handle(action) }
            }
        }
        refreshPermissions()
    }

    func refreshPermissions() {
        let current = DictationPermissions(microphone: AVCaptureDevice.authorizationStatus(for: .audio) == .authorized,
                                           accessibility: AXIsProcessTrusted())
        if permissions != current { permissions = current }
        let ready = current.accessibility && monitor.install()
        if hotkeyReady != ready { hotkeyReady = ready }
    }

    func refreshSetup() {
        refreshPermissions()
        let status = SMAppService.mainApp.status
        if loginItemStatus != status {
            loginItemStatus = status
            loginItemError = nil
        }
        installations = Self.readInstallations()
        cleanupAvailable = TranscriptCleanup.canRefine
    }

    func setStartAtLogin(_ enabled: Bool) {
        let service = SMAppService.mainApp
        let status = service.status
        let registered = status == .enabled || status == .requiresApproval
        loginItemError = nil
        do {
            if enabled && !registered {
                try service.register()
            } else if !enabled && registered {
                try service.unregister()
            }
        } catch {
            loginItemError = "Couldn’t change Start at Login. \(error.localizedDescription)"
        }
        loginItemStatus = service.status
        if enabled && loginItemStatus == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
        }
    }

    private static func readInstallations() -> [SpeechModel: SpeechModel.Installation] {
        Dictionary(uniqueKeysWithValues: SpeechModel.allCases.map { ($0, LocalWhisper.installation(of: $0)) })
    }

    func installation(of choice: SpeechModel) -> SpeechModel.Installation {
        failedToLoad.contains(choice) ? .needsRepair : installations[choice] ?? .missing
    }

    func enableHotkey() {
        if AXIsProcessTrusted() {
            refreshPermissions()
        } else {
            let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
            _ = AXIsProcessTrustedWithOptions(options)
            openSettings("Privacy_Accessibility")
        }
        permissionCheck?.cancel()
        permissionCheck = Task {
            while !hotkeyReady {
                do { try await Task.sleep(for: .seconds(1)) } catch { return }
                refreshPermissions()
            }
        }
    }

    func enableMicrophone() {
        if AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined {
            Task {
                _ = await AVCaptureDevice.requestAccess(for: .audio)
                refreshPermissions()
            }
        } else {
            openSettings("Privacy_Microphone")
        }
    }

    private func openSettings(_ pane: String) {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(pane)") {
            NSWorkspace.shared.open(url)
        }
    }

    func selectModel(_ choice: SpeechModel) {
        guard canChangeModel, installation(of: choice) == .ready else { return }
        activateModel(choice)
        installError = nil
        message = ""
    }

    func installModel(_ choice: SpeechModel) {
        guard canChangeModel else { return }
        let repairing = installation(of: choice) == .needsRepair
        let previousPreview = preview
        let previousWork = work
        preview = nil
        installingModel = choice
        installError = nil
        message = ""
        Task {
            defer { installingModel = nil }
            await previousPreview?.value
            await previousWork?.value
            do {
                try await model.install(choice, repairing: repairing)
                failedToLoad.remove(choice)
                refreshSetup()
                activateModel(choice)
                message = "\(choice.accuracy) accuracy is ready."
            } catch {
                refreshSetup()
                logger.error("Download failed: \(error.localizedDescription, privacy: .private)")
                installError = "Couldn’t finish the download. Check your connection and available storage, then try again."
            }
        }
    }

    private func activateModel(_ choice: SpeechModel) {
        selectedModel = choice
        modelChoice = choice
        UserDefaults.standard.set(choice.rawValue, forKey: "speechModel")
    }

    private func handle(_ action: TriggerGesture.Action) {
        switch action {
        case .start: start()
        case .finish: finish()
        case .cancel: cancel()
        case .nextProfile: profile = profile.next
        }
    }

    private func setActivity(_ next: Activity, title: String = "") {
        activity = next
        pill.show(next, title: title)
    }

    private func start() {
        guard work == nil, installingModel == nil, recording == nil else { monitor.reset(); return }
        dismissal?.cancel()
        refreshPermissions()
        guard permissions.microphone, hotkeyReady, modelInstalled else {
            monitor.reset()
            flash(.error, "Open LowKey Settings to finish setup.", title: "Finish LowKey setup")
            return
        }
        let id = UUID()
        let app = NSWorkspace.shared.frontmostApplication
        let destination = InsertionTarget.current(in: app)
        let writingProfile = profile.resolved(for: app?.bundleIdentifier)
        let selectedCleanupMode = cleanupMode
        let prompts = cleanupPrompts
        let needsWindowTitle = selectedCleanupMode == .appleIntelligence && prompts.uses(.windowTitle, for: writingProfile)
            && TranscriptCleanup.canRefine
        let promptContext = TranscriptCleanup.PromptContext(
            appName: app?.localizedName,
            windowTitle: needsWindowTitle ? (destination?.windowTitle ?? InsertionTarget.focusedWindowTitle(in: app)) : nil,
            bundleIdentifier: app?.bundleIdentifier
        )
        let started = ContinuousClock.now
        session = id
        message = ""
        setActivity(.listening)
        let input = AudioProcessor()
        let audio = RecordingAudio()
        let inputDeviceID = audioInput?.resolve(in: AudioInput.available())?.deviceID
        do {
            try input.startRecordingLive(inputDeviceID: inputDeviceID) { @Sendable [weak self] buffer in
                audio.append(buffer)
                let amplitude = CGFloat(min(1, (SpeechAudio.rms(buffer[...]) * 12).squareRoot()))
                Task { @MainActor [weak self] in
                    guard let self, session == id, activity == .listening else { return }
                    pill.state.level = amplitude
                }
            }
            let cleanup = selectedCleanupMode == .appleIntelligence
                ? TranscriptCleanup.prepare(for: writingProfile, prompts: prompts, context: promptContext) : nil
            recording = Recording(processor: input, audio: audio, started: started, destination: destination,
                                  cleanupMode: selectedCleanupMode, cleanup: cleanup)
            if showLiveTranscript { startPreview(for: audio, using: selectedModel, session: id) }
        } catch {
            input.stopRecording()
            monitor.reset()
            logger.error("Microphone startup failed: \(error.localizedDescription, privacy: .private)")
            flash(.error, "Check Audio input in LowKey Settings → Dictation or choose another microphone.",
                  title: "Microphone unavailable")
        }
    }

    private func startPreview(for audio: RecordingAudio, using choice: SpeechModel, session id: UUID) {
        let previous = preview
        preview = Task { [weak self] in
            await previous?.value
            var lastCount = 0
            do {
                while !Task.isCancelled {
                    try await Task.sleep(for: .milliseconds(400))
                    guard let self, session == id, activity == .listening else { return }
                    guard let snapshot = audio.preview(after: lastCount) else { continue }
                    lastCount = snapshot.count
                    let text = try await model.transcribe(snapshot.samples, using: choice, preview: true)
                    guard !Task.isCancelled, session == id, activity == .listening else { return }
                    if let text, !text.isEmpty { pill.showTranscript(text) }
                }
            } catch {
                // Final transcription retries with the complete recording.
            }
        }
    }

    private func finish() {
        guard let recording else { return }
        let elapsed = recording.started.duration(to: .now)
        recording.processor.stopRecording()
        self.recording = nil
        preview?.cancel()
        let samples = recording.audio.snapshot()
        guard samples.count >= SpeechAudio.minimumSamples else {
            if elapsed >= .milliseconds(400) {
                logger.notice("Recording was too short to transcribe (\(samples.count) samples).")
                flash(.error, "Check the microphone input level in System Settings → Sound → Input.",
                      title: "Too little microphone audio")
            } else {
                setActivity(.idle)
            }
            return
        }
        let previous = preview
        preview = nil
        let id = session
        let choice = selectedModel
        let destination = recording.destination
        let cleanup = recording.cleanup
        let cleanupMode = recording.cleanupMode
        setActivity(.processing)
        work = Task {
            defer { work = nil }
            await previous?.value
            do {
                try Task.checkCancellation()
                guard let raw = try await model.transcribe(samples, using: choice) else {
                    guard session == id else { return }
                    logger.notice("No speech signal detected in \(samples.count) samples.")
                    flash(.error, "Try speaking closer to the microphone or check its input level.",
                          title: "No speech detected")
                    return
                }
                try Task.checkCancellation()
                guard session == id else { return }
                guard !raw.isEmpty else { flash(.error, "No words recognized."); return }
                if cleanup != nil { setActivity(.cleaning) }
                let text = await TranscriptCleanup.clean(raw, mode: cleanupMode, using: cleanup)
                try Task.checkCancellation()
                guard session == id else { return }
                guard !text.isEmpty else { flash(.error, "No words recognized."); return }
                switch try insertion.insert(text, at: destination) {
                case .pasted: flash(.done, "Dictation finished.")
                case .copied: flash(.copied, "Copied to clipboard.")
                }
            } catch {
                guard session == id, !Task.isCancelled else { return }
                if error as? DictationError == .repairModel { failedToLoad.insert(choice) }
                logger.error("Dictation failed: \(error.localizedDescription, privacy: .private)")
                let detail = (error as? DictationError)?.errorDescription ?? "Try dictating again. If the problem continues, check Setup in LowKey Settings."
                flash(.error, detail, title: "Dictation couldn’t finish")
            }
        }
    }

    private func flash(_ state: Activity, _ detail: String, title: String = "") {
        dismissal?.cancel()
        message = detail
        setActivity(state, title: title.isEmpty ? detail : title)
        let duration: Duration = switch state {
        case .error: .seconds(3)
        case .copied: .seconds(1.5)
        default: .milliseconds(400)
        }
        dismissal = Task {
            do { try await Task.sleep(for: duration) } catch { return }
            setActivity(.idle)
        }
    }

    private func cancel() {
        session = UUID()
        monitor.reset()
        dismissal?.cancel()
        work?.cancel()
        preview?.cancel()
        recording?.processor.stopRecording()
        recording = nil
        setActivity(.idle)
    }

    func stop() {
        cancel()
        permissionCheck?.cancel()
        monitor.stop()
        insertion.restore()
    }
}
