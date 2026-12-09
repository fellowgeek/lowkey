import Foundation

enum SpeechModel: String, CaseIterable, Identifiable {
    case base, small, balanced

    enum Installation { case missing, ready, needsRepair }

    var id: Self { self }

    static func preferred(savedValue: String?) -> Self {
        savedValue.flatMap(Self.init(rawValue:)) ?? .balanced
    }

    var accuracy: String {
        switch self {
        case .base: "Low"
        case .small: "Medium"
        case .balanced: "High"
        }
    }

    var name: String {
        switch self {
        case .base: "Base English"
        case .small: "Small English"
        case .balanced: "Distil Large v3"
        }
    }

    var variant: String {
        switch self {
        case .base: "openai_whisper-base.en"
        case .small: "openai_whisper-small.en_217MB"
        case .balanced: "distil-whisper_distil-large-v3_594MB"
        }
    }

    var tokenizerRepo: String {
        switch self {
        case .base: "openai/whisper-base.en"
        case .small: "openai/whisper-small.en"
        case .balanced: "openai/whisper-large-v3"
        }
    }

    func receipt(in directory: URL) -> URL {
        directory.appending(path: "\(rawValue)-v1.json")
    }
}
