import AppKit
import SwiftUI

@MainActor
final class SettingsTabs: NSTabViewController {
    init(controller: DictationController) {
        super.init(nibName: nil, bundle: nil)
        tabStyle = .toolbar
        transitionOptions = []
        canPropagateSelectedChildViewControllerTitle = false
        let dictation = DictationSettings(controller: controller) { [weak self] in
            self?.showSetup()
        }
        add("Dictation", symbol: "waveform", view: dictation)
        add("Setup", symbol: "slider.horizontal.3", view: SetupSettings(controller: controller))
        add("Advanced", symbol: "gearshape.2", view: ProfileEditor(controller: controller))
    }

    required init?(coder: NSCoder) { fatalError("Use init(controller:)") }

    func showSetup() {
        selectedTabViewItemIndex = 1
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

private struct SetupSettings: View {
    @ObservedObject var controller: DictationController

    var body: some View {
        Form {
            Section("Speech recognition") {
                AccuracySettings(controller: controller)
            }
            Section("Permissions") {
                permissionRow("Microphone", detail: "Record your voice while you dictate.", allowed: controller.permissions.microphone,
                              action: controller.enableMicrophone)
                permissionRow("Accessibility", detail: "Use shortcuts and insert text in other apps.", allowed: controller.permissions.accessibility,
                              action: controller.enableHotkey)
            }
            Section {
                Toggle(isOn: Binding(get: { controller.loginItemStatus == .enabled }, set: controller.setStartAtLogin)) {
                    Text("Start at Login")
                    if controller.loginItemStatus == .requiresApproval {
                        Text("Allow LowKey in Login Items in System Settings.")
                    } else if let error = controller.loginItemError {
                        Text(error)
                    }
                }
                .toggleStyle(.switch)
            }
            if !controller.message.isEmpty {
                Section("Latest activity") {
                    Text(controller.message).fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
            }
            Section {
                Link(destination: URL(string: "https://example.com")!) {
                    HStack {
                        Text("Privacy Policy")
                        Spacer()
                        Image(systemName: "arrow.up.right").accessibilityHidden(true)
                    }
                }
                .accessibilityLabel("Privacy Policy")
            }
        }
        .formStyle(.grouped)
    }

    private func permissionRow(_ title: String, detail: String, allowed: Bool, action: @escaping () -> Void) -> some View {
        SettingRow(title: title, detail: detail) {
            if allowed {
                Label("Allowed", systemImage: "checkmark").foregroundStyle(.secondary)
                    .accessibilityLabel("\(title) allowed")
            } else {
                Button("Enable…", action: action).accessibilityLabel("Enable \(title)")
            }
        }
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
