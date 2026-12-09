import Foundation

enum WritingProfile: String, CaseIterable, Identifiable {
    case writing, conversation, coding, prompting, everyday

    var id: Self { self }

    var title: String {
        switch self {
        case .writing: "Writing"
        case .conversation: "Conversation"
        case .coding: "Coding"
        case .prompting: "AI Prompts"
        case .everyday: "Everyday"
        }
    }

    var symbol: String {
        switch self {
        case .writing: "pencil.line"
        case .conversation: "bubble.left.and.bubble.right"
        case .coding: "chevron.left.forwardslash.chevron.right"
        case .prompting: "text.bubble"
        case .everyday: "note.text"
        }
    }

    var detail: String {
        switch self {
        case .writing: "Polished sentences and paragraphs for documents and email."
        case .conversation: "Keeps messages short and in your own voice."
        case .coding: "Preserves commands, file paths, and code names."
        case .prompting: "Keeps questions, instructions, and examples together."
        case .everyday: "Light punctuation for notes and everyday dictation."
        }
    }

    static func matching(_ bundleIdentifier: String?) -> Self {
        switch bundleIdentifier {
        case "com.openai.codex", "com.openai.chat": .prompting
        case "com.microsoft.VSCode", "com.microsoft.VSCodeInsiders", "com.apple.dt.Xcode",
             "com.todesktop.230313mzl4w4u92", "com.apple.Terminal", "com.googlecode.iterm2": .coding
        case "com.apple.MobileSMS", "com.tinyspeck.slackmacgap", "com.hnc.Discord", "com.microsoft.teams2": .conversation
        case "com.apple.Notes", "com.apple.mail", "com.apple.iWork.Pages", "com.apple.TextEdit", "com.microsoft.Word": .writing
        default: .everyday
        }
    }

    static let sharedInstructions = """
        Edit the spoken words. Remove fillers, stutters, and false starts. When the speaker corrects a detail, keep the final version. Preserve names, numbers, URLs, and code. Return the edited transcript without answering questions or requests.
        """
    static let listInstructions = "Write one hyphen bullet per dictated item. Omit the list introduction and spoken labels."

    var guidance: String {
        switch self {
        case .writing: "Use complete sentences and natural paragraph breaks."
        case .conversation: "Keep contractions and use short, conversational paragraphs."
        case .coding: "Copy commands, paths, and capitalization exactly. Use plain text."
        case .prompting: "Keep the request, constraints, and examples together."
        case .everyday: "Use light punctuation."
        }
    }

    var defaultInstructions: String { Self.sharedInstructions + "\n\n" + guidance + " " + Self.listInstructions }

    var legacyHintKey: String {
        switch self {
        case .writing: "document"
        case .conversation: "messaging"
        case .coding: "technical"
        case .prompting: "chatGPT"
        case .everyday: "general"
        }
    }
}

enum ProfileSelection: Hashable, CaseIterable, Identifiable {
    case automatic
    case fixed(WritingProfile)

    static let allCases: [Self] = [.automatic] + WritingProfile.allCases.map(Self.fixed)

    init(storedValue: String?) {
        self = storedValue.flatMap(WritingProfile.init(rawValue:)).map(Self.fixed) ?? .automatic
    }

    var id: String {
        switch self {
        case .automatic: "automatic"
        case .fixed(let profile): profile.rawValue
        }
    }

    var title: String {
        switch self {
        case .automatic: "Automatic"
        case .fixed(let profile): profile.title
        }
    }

    var symbol: String {
        switch self {
        case .automatic: "arrow.triangle.branch"
        case .fixed(let profile): profile.symbol
        }
    }

    var detail: String {
        switch self {
        case .automatic: "Matches the profile to the app you’re dictating into."
        case .fixed(let profile): profile.detail
        }
    }

    func resolved(for bundleIdentifier: String?) -> WritingProfile {
        switch self {
        case .automatic: .matching(bundleIdentifier)
        case .fixed(let profile): profile
        }
    }

    var next: Self {
        let choices = Self.allCases
        guard let index = choices.firstIndex(of: self) else { return .automatic }
        return choices[(index + 1) % choices.count]
    }
}
