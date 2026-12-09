import SwiftUI

struct SettingsView: View {
    @ObservedObject var controller: DictationController
    @StateObject private var promptEditor = PromptEditorState()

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
        VStack(alignment: .leading, spacing: 12) {
            Text("Speech recognition").font(.headline)
                .accessibilityAddTraits(.isHeader)
            AccuracySettings(controller: controller)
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
