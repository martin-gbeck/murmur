import Foundation
import Testing
@testable import Murmur

/// What OpenAI is sent, without sending it.
@Suite struct OpenAIRequestTests {
    private func body(language: String) -> String {
        String(decoding: OpenAIClient.transcriptionBody(
            Data("audio".utf8), filename: "a.wav", model: "gpt-transcribe", language: language, boundary: "b"), as: UTF8.self)
    }

    /// gpt-transcribe takes a list of languages where the older models took one `language`.
    @Test func aChosenLanguageGoesAsAList() {
        #expect(body(language: "da").contains("name=\"languages[]\"\r\n\r\nda\r\n"))
        #expect(!body(language: "da").contains("name=\"language\""))
        #expect(body(language: "da").contains("name=\"model\"\r\n\r\ngpt-transcribe\r\n"))
    }

    @Test func automaticLanguageSendsNone() {
        #expect(!body(language: "auto").contains("language"))
    }

    /// gpt-6-luna refuses temperature 0 while it reasons.
    @Test func theCleanupRunsWithoutReasoning() {
        let payload = OpenAIClient.chatPayload(system: "s", user: "u", model: "gpt-6-luna")
        #expect(payload["reasoning_effort"] as? String == "none")
        #expect(payload["temperature"] as? Int == 0)
        #expect(payload["model"] as? String == "gpt-6-luna")
    }
}
