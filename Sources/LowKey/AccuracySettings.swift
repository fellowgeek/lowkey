import SwiftUI

struct AccuracySettings: View {
    @ObservedObject var controller: DictationController
    @State private var showingInfo = false
    private var choice: SpeechModel { controller.modelChoice }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text("Speech accuracy").font(.headline)
                Button { showingInfo.toggle() } label: {
                    Image(systemName: "info.circle")
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("About speech accuracy")
                .help("About speech accuracy")
                .popover(isPresented: $showingInfo) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(choice.accuracy) accuracy").font(.headline)
                        Text("This level uses the \(choice.name) Whisper model. Lower levels favor speed and higher levels favor accuracy.")
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .frame(width: 248)
                }
                Spacer()
                Picker("Accuracy", selection: $controller.modelChoice) {
                    ForEach(SpeechModel.allCases) { model in Text(model.accuracy).tag(model) }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 208)
                .disabled(!controller.canChangeModel)
            }
            HStack {
                if controller.installingModel == choice {
                    ProgressView().controlSize(.small)
                    Text("Preparing speech model…")
                } else {
                    Text(status)
                    Spacer()
                    action
                }
            }
            .font(.callout)
            .foregroundStyle(.secondary)
            if let error = controller.installError {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var status: String {
        switch controller.installation(of: choice) {
        case .needsRepair: "Some downloaded files need repair."
        case .missing: "Download this level to use it on your Mac."
        case .ready: choice == controller.selectedModel ? "\(choice.accuracy) accuracy is in use." : "Downloaded and ready to use."
        }
    }

    @ViewBuilder private var action: some View {
        Group {
            switch controller.installation(of: choice) {
            case .missing:
                Button("Download & Use") { controller.installModel(choice) }
            case .needsRepair:
                Button("Repair Download") { controller.installModel(choice) }
            case .ready:
                if choice != controller.selectedModel {
                    Button("Use \(choice.accuracy) Accuracy") { controller.selectModel(choice) }
                }
            }
        }
        .buttonStyle(.borderedProminent)
        .disabled(!controller.canChangeModel)
    }
}
