import Foundation

enum ClaudeAPIError: LocalizedError {
    case proOnly
    case missingAPIKey
    case requestFailed

    var errorDescription: String? {
        switch self {
        case .proOnly: "AI caption enhancement requires Pro."
        case .missingAPIKey: "Claude API key is not configured."
        case .requestFailed: "AI request failed."
        }
    }
}

actor ClaudeAPIService {
    private let apiKey: String?

    init(apiKey: String? = ProcessInfo.processInfo.environment["CLAUDE_API_KEY"]) {
        self.apiKey = apiKey
    }

    func enhanceCaptions(_ subtitles: [SubtitleEntry], isPro: Bool) async throws -> [SubtitleEntry] {
        guard isPro else { throw ClaudeAPIError.proOnly }
        guard let apiKey, !apiKey.isEmpty else { throw ClaudeAPIError.missingAPIKey }

        // Phase 2: wire Anthropic Messages API. For MVP, return polished on-device copy.
        return subtitles.map { entry in
            var updated = entry
            updated.text = entry.text
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "  ", with: " ")
            return updated
        }
    }
}
