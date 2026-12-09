import CryptoKit
import Foundation
@preconcurrency import WhisperKit

actor LocalWhisper {
    static let directory = URL.applicationSupportDirectory.appending(path: "LowKey")
    private static let modelRepo = HubApiWrapper.Repo(id: "argmaxinc/whisperkit-coreml")
    private static let tokenizerFiles = ["config.json", "tokenizer.json", "tokenizer_config.json"]
    private static let components = ["AudioEncoder", "MelSpectrogram", "TextDecoder"]
    private let directory: URL
    private let hub: HubApiWrapper
    private var loaded: (model: SpeechModel, engine: WhisperKit)?
    private var eviction: Task<Void, Never>?

    init(directory: URL = LocalWhisper.directory) {
        self.directory = directory
        hub = HubApiWrapper(downloadBase: directory)
    }

    static func installation(of model: SpeechModel, in directory: URL = LocalWhisper.directory) -> SpeechModel.Installation {
        let receipt = model.receipt(in: directory)
        let hub = HubApiWrapper(downloadBase: directory)
        let tokenizerFolder = hub.localRepoLocation(.init(id: model.tokenizerRepo))
        let modelFolder = hub.localRepoLocation(modelRepo).appending(path: model.variant)
        guard FileManager.default.fileExists(atPath: receipt.path) else {
            return FileManager.default.fileExists(atPath: modelFolder.path) ? .needsRepair : .missing
        }
        guard let saved = try? JSONDecoder().decode([String: Data].self, from: Data(contentsOf: receipt)),
              let current = try? tokenizerDigests(in: tokenizerFolder), current == saved else { return .needsRepair }
        for component in components {
            let folder = modelFolder.appending(path: "\(component).mlmodelc")
            for file in ["coremldata.bin", "model.mil", "weights/weight.bin"] {
                let size = try? folder.appending(path: file).resourceValues(forKeys: [.fileSizeKey]).fileSize
                if (size ?? 0) == 0 { return .needsRepair }
            }
        }
        return .ready
    }

    // Only the explicit install action contacts the model hub.
    func install(_ model: SpeechModel, repairing: Bool) async throws {
        eviction?.cancel()
        loaded = nil
        if repairing {
            // A matching hub receipt would otherwise let a damaged file skip verification.
            for (repo, path) in [(Self.modelRepo, model.variant), (.init(id: model.tokenizerRepo), "")] {
                let receipts = hub.localRepoLocation(repo).appending(path: ".cache/huggingface/download").appending(path: path)
                if FileManager.default.fileExists(atPath: receipts.path) { try FileManager.default.removeItem(at: receipts) }
            }
        }
        let models = try await hub.snapshot(from: Self.modelRepo, matching: ["\(model.variant)/*"])
        let tokenizer = try await hub.snapshot(from: .init(id: model.tokenizerRepo), matching: Self.tokenizerFiles)
        let digests = try Self.tokenizerDigests(in: tokenizer)
        let engine = try await loadLocal(modelFolder: models.appending(path: model.variant), tokenizerFolder: tokenizer)
        try JSONEncoder().encode(digests).write(to: model.receipt(in: directory), options: .atomic)
        loaded = (model, engine)
        scheduleEviction()
    }

    private static func tokenizerDigests(in folder: URL) throws -> [String: Data] {
        try Dictionary(uniqueKeysWithValues: Self.tokenizerFiles.map { name in
            let data = try Data(contentsOf: folder.appending(path: name))
            return (name, Data(SHA256.hash(data: data)))
        })
    }

    private func loadLocal(modelFolder: URL, tokenizerFolder: URL) async throws -> WhisperKit {
        try await WhisperKit(WhisperKitConfig(modelFolder: modelFolder.path,
                                              tokenizerFolder: tokenizerFolder,
                                              verbose: false, load: true, download: false))
    }

    // The controller drains any preview task before running the final pass or an install.
    func transcribe(_ samples: [Float], using model: SpeechModel, preview: Bool = false) async throws -> String? {
        try Task.checkCancellation()
        let speech = SpeechAudio.trimmed(samples)
        guard !speech.isEmpty else { return nil }
        eviction?.cancel()
        defer { scheduleEviction() }
        if loaded?.model != model {
            loaded = nil
            let tokenizerFolder = hub.localRepoLocation(.init(id: model.tokenizerRepo))
            // WhisperKit can fetch an absent or invalid tokenizer even with model downloads off.
            // Accept only the local files that loaded successfully during setup.
            guard let receipt = try? Data(contentsOf: model.receipt(in: directory)),
                  let saved = try? JSONDecoder().decode([String: Data].self, from: receipt),
                  let current = try? Self.tokenizerDigests(in: tokenizerFolder), current == saved else {
                throw DictationError.repairModel
            }
            let modelFolder = hub.localRepoLocation(Self.modelRepo).appending(path: model.variant)
            do {
                let engine = try await loadLocal(modelFolder: modelFolder, tokenizerFolder: tokenizerFolder)
                loaded = (model, engine)
            } catch {
                try Task.checkCancellation()
                throw DictationError.repairModel
            }
        }
        try Task.checkCancellation()
        guard let engine = loaded?.engine else { throw DictationError.repairModel }
        var options = DecodingOptions(language: "en", skipSpecialTokens: true)
        if preview {
            options.temperatureFallbackCount = 0
            options.withoutTimestamps = true
        }
        let results = try await engine.transcribe(audioArray: speech, decodeOptions: options)
        try Task.checkCancellation()
        return results.map(\.text).joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func scheduleEviction() {
        eviction?.cancel()
        eviction = Task {
            do { try await Task.sleep(for: .seconds(300)) } catch { return }
            loaded = nil
        }
    }
}

enum DictationError: LocalizedError {
    case repairModel, clipboard
    var errorDescription: String? {
        switch self {
        case .repairModel: "Open LowKey Settings, go to Setup, and choose Repair Download."
        case .clipboard: "LowKey could not write the transcript to the clipboard."
        }
    }
}
