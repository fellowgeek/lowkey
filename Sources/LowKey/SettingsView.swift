import AppKit
import SwiftUI

@MainActor
final class SettingsTabs: NSTabViewController {
    private static let setupTab = "Setup"

    init(controller: DictationController) {
        super.init(nibName: nil, bundle: nil)
        tabStyle = .toolbar
        transitionOptions = []
        canPropagateSelectedChildViewControllerTitle = false
        add(Self.setupTab, symbol: "checklist", view: SetupSettings(controller: controller))
        let dictation = DictationSettings(controller: controller) { [weak self] in
            self?.showSetup()
        }
        add("Dictation", symbol: "waveform", view: dictation)
        add("Advanced", symbol: "gearshape.2", view: ProfileEditor(controller: controller))
    }

    required init?(coder: NSCoder) { fatalError("Use init(controller:)") }

    func showSetup() {
        tabView.selectTabViewItem(withIdentifier: Self.setupTab)
    }

    private func add(_ title: String, symbol: String, view: some View) {
        let item = NSTabViewItem(viewController: NSHostingController(rootView: view))
        item.label = title
        item.identifier = title
        item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
        addTabViewItem(item)
    }
}

private struct SettingRow<Control: View>: View {
    let title: String
    var detail: String? = nil
    @ViewBuilder var control: () -> Control

    var body: some View {
        LabeledContent {
            control()
        } label: {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                if let detail {
                    Text(detail).font(.callout).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

private struct DictationSettings: View {
    @ObservedObject var controller: DictationController
    let openSetup: () -> Void

    var body: some View {
        Form {
            if !controller.modelInstalled || !controller.permissions.microphone || !controller.hotkeyReady {
                Section {
                    LabeledContent {
                        Button("Open Setup", action: openSetup)
                    } label: {
                        Label("Finish setting up dictation", systemImage: "mic.badge.plus")
                    }
                }
            }
            Section("Writing") {
                SettingRow(title: "Profile", detail: controller.cleanupMode == .appleIntelligence
                           ? controller.profile.detail : "Choose Apple Intelligence cleanup to use a writing profile.") {
                    Picker("Profile", selection: $controller.profile) {
                        ForEach(ProfileSelection.allCases) { choice in
                            Label(choice.title, systemImage: choice.symbol).tag(choice)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 156, alignment: .trailing)
                }
                LabeledContent("Switch profiles") {
                    Text(ProfileShortcut.displayName)
                        .accessibilityLabel(ProfileShortcut.spokenName)
                        .help("Press Control, Shift, and Space together in any app.")
                }
                SettingRow(title: "Text cleanup", detail: controller.cleanupMode.detail(appleIntelligenceAvailable: controller.cleanupAvailable)) {
                    Picker("Text cleanup", selection: $controller.cleanupMode) {
                        ForEach(TranscriptCleanup.Mode.allCases) { Text($0.title).tag($0) }
                    }
                    .labelsHidden()
                    .frame(width: 156, alignment: .trailing)
                }
            }
            Section("Recording") {
                AudioInputPicker(selection: $controller.audioInput)
                    .disabled(controller.activity == .listening)
                SettingRow(title: "Dictation shortcut") {
                    Picker("Dictation shortcut", selection: $controller.key) {
                        ForEach(TriggerKey.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .labelsHidden()
                    .frame(width: 156, alignment: .trailing)
                }
                SettingRow(title: "Recording mode", detail: "Press Esc to cancel a dictation.") {
                    Picker("Recording mode", selection: $controller.mode) {
                        ForEach(TriggerMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .labelsHidden()
                    .frame(width: 156, alignment: .trailing)
                }
                Toggle(isOn: $controller.showLiveTranscript) {
                    Text("Live transcript")
                    Text("Show words in the recording pill as you speak.")
                }
                .toggleStyle(.switch)
            }
        }
        .formStyle(.grouped)
    }
}

private struct AudioInputPicker: View {
    @Binding var selection: AudioInputPreference?
    @State private var inputs: [AudioInput] = []

    private var selectedUID: Binding<String?> {
        Binding(get: { selection?.uid }, set: { uid in
            selection = inputs.first { $0.uid == uid }.map(AudioInputPreference.init)
        })
    }

    var body: some View {
        let selected = selection?.resolve(in: inputs)
        let unavailable = selection != nil && selected == nil
        let detail = unavailable ? "Input unavailable. Using System Default." : nil
        SettingRow(title: "Audio input", detail: detail) {
            Picker("Audio input", selection: selectedUID) {
                Text("System Default").tag(nil as String?)
                if unavailable, let selection {
                    Label(selection.name, systemImage: "exclamationmark.triangle")
                        .tag(selection.uid).disabled(true)
                }
                ForEach(inputs) { input in
                    Text(input.name).tag(input.uid)
                }
            }
            .labelsHidden()
            .frame(maxWidth: 320, alignment: .trailing)
            .help(selected?.name ?? selection?.name ?? "Use the input selected in macOS Sound settings.")
        }
        .task { await AudioInput.observe { inputs = $0 } }
    }
}

private struct SetupSettings: View {
    @ObservedObject var controller: DictationController

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                checklist
                startAtLogin
                if !controller.message.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Latest activity").font(.headline)
                        Text(controller.message).textSelection(.enabled)
                    }
                }
                Divider()
                Link(destination: URL(string: "https://fellowgeek.github.io/lowkey/privacy.html")!) {
                    HStack(spacing: 4) {
                        Text("Privacy Policy")
                        Image(systemName: "arrow.up.right").imageScale(.small).accessibilityHidden(true)
                    }
                }
                .font(.callout)
                .accessibilityLabel("Privacy Policy")
            }
            .frame(maxWidth: 640, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
    }

    private var header: some View {
        let steps = [controller.modelInstalled && controller.installingModel == nil,
                     controller.permissions.microphone, controller.hotkeyReady]
        let completed = steps.count(where: { $0 })
        let ready = completed == steps.count
        return HStack(spacing: 14) {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .frame(width: 56, height: 56)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(ready ? "Ready to dictate" : "Set up dictation")
                    .font(.title.bold())
                    .accessibilityAddTraits(.isHeader)
                Group {
                    if ready {
                        switch controller.mode {
                        case .hold: Text("In a text field, hold \(controller.key.rawValue) to speak and release to insert.")
                        case .toggle: Text("In a text field, tap \(controller.key.rawValue) to speak and tap again to insert.")
                        }
                    } else {
                        Text("\(completed) of \(steps.count) setup steps complete.")
                    }
                }
                .foregroundStyle(.secondary)
            }
        }
    }

    private var checklist: some View {
        let retryShortcut = controller.permissions.accessibility && !controller.hotkeyReady
        return VStack(spacing: 0) {
            checklistRow(symbol: "waveform") {
                AccuracySettings(controller: controller)
            }
            Divider()
            permissionRow("Microphone", symbol: "mic", detail: "Record your voice while you dictate.",
                          ready: controller.permissions.microphone, action: controller.enableMicrophone)
            Divider()
            permissionRow("Accessibility", symbol: "accessibility",
                          detail: retryShortcut ? "Access is allowed. Reconnect the dictation shortcut."
                                                : "Use shortcuts and insert text in other apps.",
                          ready: controller.hotkeyReady, buttonTitle: retryShortcut ? "Retry Shortcut" : nil,
                          action: controller.enableHotkey)
        }
        .padding(.horizontal, 16)
        .background(.quinary, in: RoundedRectangle(cornerRadius: 14))
    }

    private func checklistRow(symbol: String, @ViewBuilder content: () -> some View) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.secondary)
                .frame(width: 22)
                .accessibilityHidden(true)
            content()
        }
        .padding(.vertical, 13)
    }

    private func permissionRow(_ title: String, symbol: String, detail: String, ready: Bool,
                               buttonTitle: String? = nil, action: @escaping () -> Void) -> some View {
        checklistRow(symbol: symbol) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(detail).font(.callout).foregroundStyle(.secondary)
                }
                Spacer()
                if ready {
                    Label("Allowed", systemImage: "checkmark.circle.fill")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("\(title) allowed")
                } else {
                    Button(buttonTitle ?? "Enable…", action: action)
                        .accessibilityLabel(buttonTitle ?? "Enable \(title)")
                }
            }
        }
    }

    private var startAtLogin: some View {
        Toggle(isOn: Binding(get: { controller.loginItemStatus == .enabled }, set: controller.setStartAtLogin)) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Start at Login")
                if controller.loginItemStatus == .requiresApproval {
                    Text("Allow LowKey in Login Items in System Settings.").foregroundStyle(.secondary)
                } else if let error = controller.loginItemError {
                    Text(error).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .toggleStyle(.switch)
    }
}

private struct ProfileEditor: View {
    @ObservedObject var controller: DictationController
    @State private var editing: WritingProfile
    @State private var drafts: [WritingProfile: String] = [:]
    @State private var selections: [WritingProfile: TextSelection] = [:]
    @FocusState private var instructionsFocused: Bool

    init(controller: DictationController) {
        self.controller = controller
        if case let .fixed(profile) = controller.profile {
            _editing = State(initialValue: profile)
        } else {
            _editing = State(initialValue: .writing)
        }
    }

    var body: some View {
        let profile = editing
        let saved = controller.cleanupPrompts[profile]
        let draft = drafts[profile] ?? saved
        let empty = draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        Form {
            Section {
                SettingRow(title: "Profile to edit", detail: profile.detail) {
                    Picker("Profile to edit", selection: $editing) {
                        ForEach(WritingProfile.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                    }
                    .labelsHidden()
                    .frame(width: 156, alignment: .trailing)
                }
                TextEditor(text: Binding(get: { drafts[profile] ?? controller.cleanupPrompts[profile] },
                                         set: { drafts[profile] = $0 }), selection: $selections[profile])
                    .focused($instructionsFocused)
                    .id(profile)
                    .font(.body)
                    .scrollContentBackground(.hidden)
                    .frame(height: 164)
                    .padding(6)
                    .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 6))
                    .overlay { RoundedRectangle(cornerRadius: 6).strokeBorder(.quaternary) }
                    .accessibilityLabel("\(profile.title) instructions")
                if empty {
                    Label("Enter instructions to save this profile.", systemImage: "exclamationmark.circle")
                        .font(.callout)
                }
                LabeledContent("Insert detail") {
                    HStack {
                        ForEach(TranscriptCleanup.Placeholder.allCases, id: \.self) { placeholder in
                            Button(placeholder.title) { insert(placeholder, into: profile) }
                                .accessibilityLabel("Insert \(placeholder.title)")
                                .help("Insert \(placeholder.token) into the instructions")
                        }
                    }
                    .buttonStyle(.bordered)
                }
                HStack {
                    Button("Restore Default") {
                        selections[profile] = nil
                        drafts[profile] = profile.defaultInstructions
                    }
                    .disabled(draft == profile.defaultInstructions)
                    Spacer()
                    if draft != saved {
                        Button("Discard Changes") {
                            selections[profile] = nil
                            drafts[profile] = nil
                        }
                    }
                    Button("Save Changes") {
                        controller.cleanupPrompts[profile] = draft
                        drafts[profile] = nil
                    }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut("s", modifiers: .command)
                    .disabled(empty || draft == saved)
                }
            } header: {
                Text("Profile instructions")
            } footer: {
                Text("Apple Intelligence uses your saved instructions and fills in details from the app in focus when you start dictating.")
            }
        }
        .formStyle(.grouped)
    }

    private func insert(_ placeholder: TranscriptCleanup.Placeholder, into profile: WritingProfile) {
        let text = drafts[profile] ?? controller.cleanupPrompts[profile]
        let ranges: [Range<String.Index>]
        switch selections[profile]?.indices {
        case let .selection(range): ranges = [range]
        case let .multiSelection(selection): ranges = Array(selection.ranges)
        default: ranges = []
        }

        let first = ranges.first ?? text.endIndex..<text.endIndex
        var prefix = String(text[..<first.lowerBound])
        if ranges.isEmpty, text.last?.isWhitespace == false { prefix.append("\n") }
        prefix += placeholder.token
        var suffix = text[first.upperBound...]
        suffix.removeSubranges(RangeSet(ranges.dropFirst()))
        let updated = prefix + suffix

        drafts[profile] = updated
        let caret = String.Index(utf16Offset: prefix.utf16.count, in: updated)
        selections[profile] = TextSelection(insertionPoint: caret)
        instructionsFocused = true
    }
}
