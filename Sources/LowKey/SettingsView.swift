import SwiftUI

struct SettingsView: View {
    @ObservedObject var controller: DictationController
    @StateObject private var promptEditor = PromptEditorState()
    private var choice: SpeechModel { controller.modelChoice }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            modelSettings
            Divider()
            dictationSettings
        }
        .padding(22)
        .frame(width: 470)
        .fixedSize(horizontal: true, vertical: true)
        .sheet(isPresented: $promptEditor.isPresented) {
            PromptEditorView(editor: promptEditor) { controller.cleanupPrompts = $0 }
        }
    }

    private var modelSettings: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Speech Model").font(.headline)
                .accessibilityAddTraits(.isHeader)
            Picker("Speech model", selection: $controller.modelChoice) {
                ForEach(SpeechModel.allCases) { model in Text(model.name).tag(model) }
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .disabled(!controller.canChangeModel)

            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(choice.detail).font(.callout)
                    Text(modelStatus).font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                modelAction
            }
            if let error = controller.installError {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var modelStatus: String {
        if controller.installingModel == choice { return "Preparing speech model…" }
        if !controller.installedModels.contains(choice) { return "Download required" }
        return choice == controller.selectedModel ? "In use" : "Downloaded"
    }

    @ViewBuilder private var modelAction: some View {
        if controller.installingModel == choice {
            ProgressView().controlSize(.small).accessibilityLabel("Preparing speech model")
        } else if controller.installedModels.contains(choice) {
            if choice == controller.selectedModel {
                Button("Repair Download") { controller.installModel(choice) }
                    .disabled(!controller.canChangeModel)
            } else {
                Button("Use Model") { controller.selectModel(choice) }
                    .buttonStyle(.borderedProminent)
                    .disabled(!controller.canChangeModel)
            }
        } else {
            Button("Download & Use") { controller.installModel(choice) }
                .buttonStyle(.borderedProminent)
                .disabled(!controller.canChangeModel)
        }
    }

    private var dictationSettings: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Dictation").font(.headline)
                .accessibilityAddTraits(.isHeader)
            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 9) {
                GridRow {
                    Text("Shortcut")
                    Picker("Shortcut", selection: $controller.key) {
                        ForEach(TriggerKey.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }.labelsHidden().frame(width: 154)
                }
                GridRow {
                    Text("Recording mode")
                    Picker("Recording mode", selection: $controller.mode) {
                        ForEach(TriggerMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }.labelsHidden().frame(width: 154)
                        .help("Press Esc to cancel a dictation.")
                }
                GridRow {
                    Text("Live transcript")
                    Toggle("Show live transcript in the recording bubble", isOn: $controller.showLiveTranscript)
                        .labelsHidden().toggleStyle(.switch).controlSize(.small)
                }
                GridRow {
                    Text("Transcript cleanup")
                    Picker("Transcript cleanup", selection: $controller.cleanupMode) {
                        ForEach(TranscriptCleanup.Mode.allCases) { mode in Text(mode.title).tag(mode) }
                    }
                    .labelsHidden()
                    .frame(width: 154)
                    Button("Advanced…") { promptEditor.open(with: controller.cleanupPrompts) }
                        .help("Edit the Apple Intelligence prompt and app hints")
                }
            }
            Text(controller.cleanupMode.detail(appleIntelligenceAvailable: controller.cleanupAvailable))
                .font(.callout).foregroundStyle(.secondary)
        }
    }
}

@MainActor
private final class PromptEditorState: ObservableObject {
    @Published var isPresented = false
    @Published var template = TranscriptCleanup.Template.prompt
    @Published var prompts = TranscriptCleanup.Prompts()

    func open(with prompts: TranscriptCleanup.Prompts) {
        self.prompts = prompts
        template = .prompt
        isPresented = true
    }
}

private struct PromptEditorView: View {
    @ObservedObject var editor: PromptEditorState
    let save: (TranscriptCleanup.Prompts) -> Void

    var body: some View {
        let template = editor.template
        VStack(alignment: .leading, spacing: 14) {
            Text("Apple Intelligence Prompts")
                .font(.headline).accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 6) {
                Picker("Template", selection: $editor.template) {
                    ForEach(TranscriptCleanup.Template.allCases) { template in
                        Text(template.title).tag(template)
                    }
                }
                .fixedSize()
                Text(template.detail).font(.callout).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            TextEditor(text: Binding(get: { editor.prompts[template] },
                                     set: { editor.prompts[template] = $0 }))
                .id(template)
                .font(.body)
                .scrollContentBackground(.hidden)
                .padding(6)
                .frame(height: 220)
                .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Color(nsColor: .separatorColor)))
                .accessibilityLabel(template.title)
            VStack(alignment: .leading, spacing: 4) {
                Text(TranscriptCleanup.Placeholder.allCases.map(\.token).joined(separator: "  "))
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                Text("Optional placeholders use the app and window in focus when dictation starts.")
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !editor.prompts.isValid {
                Text("Enter text for the main prompt to save your changes.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            HStack {
                Button("Restore Default") { editor.prompts.restoreDefault(for: template) }
                    .disabled(editor.prompts[template] == template.defaultText)
                Spacer()
                Button("Cancel", role: .cancel) { editor.isPresented = false }.keyboardShortcut(.cancelAction)
                Button("Save") {
                    save(editor.prompts)
                    editor.isPresented = false
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!editor.prompts.isValid)
            }
        }
        .padding(20)
        .frame(width: 526)
    }
}
