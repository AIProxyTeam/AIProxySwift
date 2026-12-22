//
//  GeminiSpeechMetadataAndVoiceConfigTests.swift
//  AIProxy
//

import XCTest
import Foundation
@testable import AIProxy

/// Encoding tests for the speech fields of the Gemini TTS request:
/// `contents[].parts[].speechMetadata` and a prebuilt voice name given as any string.
/// https://ai.google.dev/gemini-api/docs/speech-generation
final class GeminiSpeechMetadataAndVoiceConfigTests: XCTestCase {

    func testTextWithSpeechMetadataStyleIsEncodable() throws {
        let part = GeminiGenerateContentRequestBody.Content.Part.textWithSpeechMetadata(
            "record",
            .init(style: "Say it as the noun.")
        )
        XCTAssertEqual(#"""
            {
              "speechMetadata" : {
                "style" : "Say it as the noun."
              },
              "text" : "record"
            }
            """#,
            try part.serialize(pretty: true)
        )
    }

    func testTextWithSpeechMetadataSpeakerAndStyleIsEncodable() throws {
        let part = GeminiGenerateContentRequestBody.Content.Part.textWithSpeechMetadata(
            "record",
            .init(speaker: "Narrator", style: "Calm and clear.")
        )
        XCTAssertEqual(#"""
            {
              "speechMetadata" : {
                "speaker" : "Narrator",
                "style" : "Calm and clear."
              },
              "text" : "record"
            }
            """#,
            try part.serialize(pretty: true)
        )
    }

    func testSpeechMetadataOmitsNilFields() throws {
        let part = GeminiGenerateContentRequestBody.Content.Part.textWithSpeechMetadata(
            "record",
            .init()
        )
        XCTAssertEqual(
            #"{"speechMetadata":{},"text":"record"}"#,
            try part.serialize()
        )
    }

    func testPlainTextPartIsUnchanged() throws {
        let part = GeminiGenerateContentRequestBody.Content.Part.text("record")
        XCTAssertEqual(#"{"text":"record"}"#, try part.serialize())
    }

    func testPrebuiltVoiceConfigWithVoiceNameEnumIsUnchanged() throws {
        let voiceConfig = GeminiGenerateContentRequestBody.GenerationConfig.SpeechConfig.VoiceConfig(
            prebuiltVoiceConfig: .init(voiceName: .kore)
        )
        XCTAssertEqual(
            #"{"prebuiltVoiceConfig":{"voiceName":"Kore"}}"#,
            try voiceConfig.serialize()
        )
        XCTAssertEqual(voiceConfig.prebuiltVoiceConfig.voiceName, .kore)
        XCTAssertEqual(voiceConfig.prebuiltVoiceConfig.rawVoiceName, "Kore")
    }

    func testPrebuiltVoiceConfigWithStringVoiceNameIsEncodable() throws {
        let voiceConfig = GeminiGenerateContentRequestBody.GenerationConfig.SpeechConfig.VoiceConfig(
            prebuiltVoiceConfig: .init(voiceName: "Brio")
        )
        XCTAssertEqual(
            #"{"prebuiltVoiceConfig":{"voiceName":"Brio"}}"#,
            try voiceConfig.serialize()
        )
        XCTAssertNil(voiceConfig.prebuiltVoiceConfig.voiceName)
        XCTAssertEqual(voiceConfig.prebuiltVoiceConfig.rawVoiceName, "Brio")
    }

    func testPrebuiltVoiceConfigWithKnownStringMapsToVoiceName() throws {
        let config = GeminiGenerateContentRequestBody.GenerationConfig.SpeechConfig.PrebuiltVoiceConfig(
            voiceName: "Kore"
        )
        XCTAssertEqual(config.voiceName, .kore)
    }

    func testSpeechRequestWithSpeechMetadataAndStringVoiceIsEncodable() throws {
        let requestBody = GeminiGenerateContentRequestBody(
            contents: [
                .init(parts: [.textWithSpeechMetadata("record", .init(style: "Say it as the noun."))])
            ],
            generationConfig: .init(
                responseModalities: ["AUDIO"],
                speechConfig: .init(voiceConfig: .init(prebuiltVoiceConfig: .init(voiceName: "Brio")))
            )
        )
        XCTAssertEqual(#"""
            {
              "contents" : [
                {
                  "parts" : [
                    {
                      "speechMetadata" : {
                        "style" : "Say it as the noun."
                      },
                      "text" : "record"
                    }
                  ]
                }
              ],
              "generationConfig" : {
                "responseModalities" : [
                  "AUDIO"
                ],
                "speechConfig" : {
                  "voiceConfig" : {
                    "prebuiltVoiceConfig" : {
                      "voiceName" : "Brio"
                    }
                  }
                }
              }
            }
            """#,
            try requestBody.serialize(pretty: true)
        )
    }
}
