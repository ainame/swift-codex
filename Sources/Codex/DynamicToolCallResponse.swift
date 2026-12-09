import Foundation

/// A client reply to an app-server dynamic tool call.
public struct DynamicToolCallResponse: ObjectModel {
    public enum Output: Hashable, Sendable {
        case contentItems([DynamicToolCallOutputContentItem])
        case structuredContent(JSONValue)
        case errorMessage(String)
    }

    public var output: Output
    public var success: Bool
    public var additionalFields: JSONObject

    /// The content items in a legacy reply. Assigning this property selects the content-items format.
    public var contentItems: [DynamicToolCallOutputContentItem] {
        get {
            guard case .contentItems(let items) = output else { return [] }
            return items
        }
        set { output = .contentItems(newValue) }
    }

    public init(contentItems: [DynamicToolCallOutputContentItem], success: Bool, additionalFields: JSONObject = [:]) {
        self.init(output: .contentItems(contentItems), success: success, additionalFields: additionalFields)
    }

    /// Use when the request advertises `supportedResultFormat: .structuredContent`.
    public init(structuredContent: JSONValue, success: Bool, additionalFields: JSONObject = [:]) {
        self.init(output: .structuredContent(structuredContent), success: success, additionalFields: additionalFields)
    }

    /// Use when the request advertises `supportedResultFormat: .structuredContent`.
    public init(errorMessage: String, additionalFields: JSONObject = [:]) {
        self.init(output: .errorMessage(errorMessage), success: false, additionalFields: additionalFields)
    }

    private init(output: Output, success: Bool, additionalFields: JSONObject) {
        self.output = output
        self.success = success
        self.additionalFields = additionalFields
    }

    public var rawJSON: JSONValue {
        losslessEncodeJSONValue(self, context: "DynamicToolCallResponse")
    }

    public init(from decoder: any Decoder) throws {
        let object = try decodeJSONObject(from: decoder, context: "DynamicToolCallResponse")
        guard case .bool(let success) = object["success"] else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Expected boolean success"))
        }
        let output: Output
        switch (object["contentItems"], object["structuredContent"], object["errorMessage"]) {
        case (.some(let items), nil, nil):
            output = .contentItems(try decodeJSONValue([DynamicToolCallOutputContentItem].self, from: items))
        case (nil, .some(let content), nil):
            output = .structuredContent(content)
        case (nil, nil, .some(.string(let message))) where !success:
            output = .errorMessage(message)
        default:
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Expected exactly one valid dynamic tool output"))
        }
        self.init(output: output, success: success, additionalFields: object.filter { !Self.wireKeys.contains($0.key) })
    }

    public func encode(to encoder: any Encoder) throws {
        var object = additionalFields.filter { !Self.wireKeys.contains($0.key) }
        object["success"] = .bool(success)
        switch output {
            case .contentItems(let items):
                object["contentItems"] = try encodeJSONValue(items)
            case .structuredContent(let content):
                object["structuredContent"] = content
            case .errorMessage(let message):
                guard !success else {
                    throw EncodingError.invalidValue(success, .init(codingPath: encoder.codingPath, debugDescription: "A dynamic tool error requires success: false"))
                }
                object["errorMessage"] = .string(message)
        }
        try JSONValue.object(object).encode(to: encoder)
    }

    private static let wireKeys: Set<String> = ["contentItems", "structuredContent", "errorMessage", "success"]
}
