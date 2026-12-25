//
//  TrustedRouterService.swift
//  AIProxy
//
//  Created by Joseph Perla on 12/25/26.
//

import Foundation

@AIProxyActor public protocol TrustedRouterService: Sendable {

    /// Initiates a non-streaming chat completion request to /v1/chat/completions.
    ///
    /// - Parameters:
    ///   - body: The request body to send to TrustedRouter. TrustedRouter's API is OpenAI compatible. See this reference:
    ///           https://trustedrouter.com/docs?utm_source=aiproxyswift
    ///   - secondsToWait: The amount of time to wait before `URLError.timedOut` is raised
    /// - Returns: The chat response. See this reference:
    ///            https://platform.openai.com/docs/api-reference/chat/object
    func chatCompletionRequest(
        body: OpenAIChatCompletionRequestBody,
        secondsToWait: UInt
    ) async throws -> OpenAIChatCompletionResponseBody

    /// Initiates a streaming chat completion request to /v1/chat/completions.
    ///
    /// - Parameters:
    ///   - body: The request body to send to TrustedRouter. TrustedRouter's API is OpenAI compatible. See this reference:
    ///           https://trustedrouter.com/docs?utm_source=aiproxyswift
    ///   - secondsToWait: The amount of time to wait before `URLError.timedOut` is raised
    /// - Returns: An async sequence of completion chunks. See this reference:
    ///            https://platform.openai.com/docs/api-reference/chat/streaming
    func streamingChatCompletionRequest(
        body: OpenAIChatCompletionRequestBody,
        secondsToWait: UInt
    ) async throws -> AsyncThrowingStream<OpenAIChatCompletionChunk, Error>

    /// Initiates an embedding request to /v1/embeddings.
    ///
    /// - Parameters:
    ///   - body: The request body to send to TrustedRouter. TrustedRouter's API is OpenAI compatible. See this reference:
    ///           https://trustedrouter.com/docs?utm_source=aiproxyswift
    ///   - secondsToWait: The amount of time to wait before `URLError.timedOut` is raised
    /// - Returns: The embeddings. See this reference:
    ///            https://platform.openai.com/docs/api-reference/embeddings/object
    func embeddingRequest(
        body: OpenAIEmbeddingRequestBody,
        secondsToWait: UInt
    ) async throws -> OpenAIEmbeddingResponseBody
}

extension TrustedRouterService {
    public func chatCompletionRequest(
        body: OpenAIChatCompletionRequestBody
    ) async throws -> OpenAIChatCompletionResponseBody {
        return try await self.chatCompletionRequest(body: body, secondsToWait: 60)
    }

    public func streamingChatCompletionRequest(
        body: OpenAIChatCompletionRequestBody
    ) async throws -> AsyncThrowingStream<OpenAIChatCompletionChunk, Error> {
        return try await self.streamingChatCompletionRequest(body: body, secondsToWait: 60)
    }

    public func embeddingRequest(
        body: OpenAIEmbeddingRequestBody
    ) async throws -> OpenAIEmbeddingResponseBody {
        return try await self.embeddingRequest(body: body, secondsToWait: 60)
    }
}
