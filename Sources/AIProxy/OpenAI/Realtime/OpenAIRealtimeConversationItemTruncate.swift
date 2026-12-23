/// Requests removal of unplayed audio from an assistant message in conversation history.
/// The server also removes the item's text transcript. Observe `conversation.item.truncated`
/// for confirmation or `error` for a rejection.
nonisolated public struct OpenAIRealtimeConversationItemTruncate: Encodable, Sendable {
    public let type = "conversation.item.truncate"
    /// ID of the assistant message from the output audio delta.
    public let itemID: String
    /// The audio part's index within the message. OpenAI currently specifies zero.
    public let contentIndex: Int
    /// Milliseconds of this part actually played, excluding queued audio.
    public let audioEndMS: Int
    /// Optional client identifier for correlating provider errors.
    public let eventID: String?

    private enum CodingKeys: String, CodingKey {
        case type
        case itemID = "item_id"
        case contentIndex = "content_index"
        case audioEndMS = "audio_end_ms"
        case eventID = "event_id"
    }

    public init(itemID: String, contentIndex: Int = 0, audioEndMS: Int, eventID: String? = nil) {
        self.itemID = itemID
        self.contentIndex = contentIndex
        self.audioEndMS = audioEndMS
        self.eventID = eventID
    }
}
