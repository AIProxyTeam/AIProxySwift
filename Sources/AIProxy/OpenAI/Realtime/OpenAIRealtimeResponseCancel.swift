/// Requests cancellation of an in-progress response. Observe `response.done` for its final status.
/// This command does not stop local playback or truncate audio in conversation history.
nonisolated public struct OpenAIRealtimeResponseCancel: Encodable, Sendable {
    public let type = "response.cancel"
    /// If omitted, the server targets the active response in the default conversation.
    public let responseID: String?
    /// Optional client identifier for correlating provider errors.
    public let eventID: String?

    private enum CodingKeys: String, CodingKey {
        case type
        case responseID = "response_id"
        case eventID = "event_id"
    }

    public init(responseID: String? = nil, eventID: String? = nil) {
        self.responseID = responseID
        self.eventID = eventID
    }
}
