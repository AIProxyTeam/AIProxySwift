//
//  HopscotchCodablesTests.swift
//  AIProxy
//
//  Created by Rob Palumbo on 12/17/26.
//

import XCTest
@testable import AIProxy

final class HopscotchCodablesTests: XCTestCase {

    func testChatCompletionResponseIsDecodable() throws {
        let serializedBody = #"""
        {
          "choices": [
            {
              "finish_reason": "stop",
              "index": 0,
              "message": {
                "content": "Hi! How can I help you today?",
                "role": "assistant"
              }
            }
          ],
          "created": 1797537120,
          "id": "202612180351593efbf15ee2aa4543",
          "model": "z-ai/glm-5.3",
          "object": "chat.completion",
          "request_id": "202612180351593efbf15ee2aa4543",
          "usage": {
            "completion_tokens": 10,
            "completion_tokens_details": {
              "reasoning_tokens": 0
            },
            "prompt_tokens": 14,
            "prompt_tokens_details": {
              "cached_tokens": 0
            },
            "total_tokens": 24
          },
          "provider": "z-ai"
        }
        """#
        let body = try OpenAIChatCompletionResponseBody.deserialize(from: serializedBody)
        XCTAssertEqual("z-ai/glm-5.3", body.model)
        XCTAssertEqual("Hi! How can I help you today?", body.choices.first?.message.content)
        XCTAssertEqual("stop", body.choices.first?.finishReason)
        XCTAssertEqual(24, body.usage?.totalTokens)
    }

    func testStreamingReasoningChunkIsDecodable() {
        let line = #"""
        data: {"id":"202612180352010b2dda676bb44345","created":1797537121,"object":"chat.completion.chunk","model":"glm-5.3","choices":[{"index":0,"delta":{"role":"assistant","reasoning_content":"The"}}]}
        """#
        let res = OpenAIChatCompletionChunk.deserialize(fromLine: line)
        XCTAssertNotNil(res)
        XCTAssertNil(res?.choices.first?.delta.content)
    }

    func testStreamingUsageChunkIsDecodable() {
        let line = #"""
        data: {"id":"20261218035203fa670f9600d3422a","created":1797537123,"object":"chat.completion.chunk","model":"glm-5.3","choices":[{"index":0,"finish_reason":"stop","delta":{"role":"assistant","content":""}}],"usage":{"prompt_tokens":14,"completion_tokens":30,"total_tokens":44,"prompt_tokens_details":{"cached_tokens":0},"completion_tokens_details":{"reasoning_tokens":19}}}
        """#
        let res = OpenAIChatCompletionChunk.deserialize(fromLine: line)
        XCTAssertEqual("stop", res?.choices.first?.finishReason)
        XCTAssertEqual(14, res?.usage?.promptTokens)
        XCTAssertEqual(30, res?.usage?.completionTokens)
        XCTAssertEqual(44, res?.usage?.totalTokens)
    }

    func testDirectServiceFactoryReturnsDirectService() {
        let service = AIProxy.hopscotchDirectService(unprotectedAPIKey: "test-key")
        XCTAssertTrue(service is HopscotchDirectService)
    }
}
