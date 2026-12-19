import Foundation
import Logging

public enum ApprovalDecision: String, Sendable, Hashable, Codable {
    case approve
    case deny
}

/// A command execution approval request (`item/commandExecution/requestApproval`).
///
/// The flat properties are a convenience subset. `params` carries the full
/// upstream metadata, such as `kind`, `commandActions`,
/// `networkApprovalContext` and proposed policy amendments, and `rawParams`
/// carries the original JSON including unknown fields.
public struct CommandApprovalRequest: Sendable, Hashable, Codable {
    public var threadID: String
    public var turnID: String
    public var itemID: String
    public var approvalID: String?
    public var command: String?
    public var workingDirectory: String?
    public var reason: String?
    /// Full upstream params. `nil` only for older servers that omit
    /// `startedAtMs`; the SDK does not invent a timestamp for them.
    public var params: CommandExecutionRequestApprovalParams?
    /// The original request params, including unknown fields.
    public var rawParams: JSONValue?

    public init(
        threadID: String,
        turnID: String,
        itemID: String,
        approvalID: String? = nil,
        command: String? = nil,
        workingDirectory: String? = nil,
        reason: String? = nil,
        params: CommandExecutionRequestApprovalParams? = nil,
        rawParams: JSONValue? = nil
    ) {
        self.threadID = threadID
        self.turnID = turnID
        self.itemID = itemID
        self.approvalID = approvalID
        self.command = command
        self.workingDirectory = workingDirectory
        self.reason = reason
        self.params = params
        self.rawParams = rawParams
    }
}

/// A file change approval request (`item/fileChange/requestApproval`).
/// See `CommandApprovalRequest` for the meaning of `params` and `rawParams`.
public struct FileChangeApprovalRequest: Sendable, Hashable, Codable {
    public var threadID: String
    public var turnID: String
    public var itemID: String
    public var reason: String?
    public var grantRoot: String?
    /// Full upstream params. `nil` only for older servers that omit `startedAtMs`.
    public var params: FileChangeRequestApprovalParams?
    /// The original request params, including unknown fields.
    public var rawParams: JSONValue?

    public init(
        threadID: String,
        turnID: String,
        itemID: String,
        reason: String? = nil,
        grantRoot: String? = nil,
        params: FileChangeRequestApprovalParams? = nil,
        rawParams: JSONValue? = nil
    ) {
        self.threadID = threadID
        self.turnID = turnID
        self.itemID = itemID
        self.reason = reason
        self.grantRoot = grantRoot
        self.params = params
        self.rawParams = rawParams
    }
}

public enum ServerRequest: Sendable, Hashable, Codable {
    case commandApproval(CommandApprovalRequest)
    case fileChangeApproval(FileChangeApprovalRequest)
    case dynamicToolCall(DynamicToolCallParams)
    case userInput(ToolRequestUserInputParams)
    case mcpElicitation(McpServerElicitationRequestParams)
    case permissionsApproval(PermissionsRequestApprovalParams)
    case authTokensRefresh(ChatgptAuthTokensRefreshParams)
    case attestation(AttestationGenerateParams)
    case currentTime(CurrentTimeReadParams)
    case unknown(method: String, params: JSONValue?)
}

public enum ServerRequestResult: Sendable, Hashable, Codable {
    /// Simplified approval: `approve` is sent as `accept`, `deny` as `decline`.
    case approval(ApprovalDecision)
    /// Any upstream command decision, including session, cancel and amendments.
    case commandExecutionApproval(CommandExecutionRequestApprovalResponse)
    /// Any upstream file change decision, including session and cancel.
    case fileChangeApproval(FileChangeRequestApprovalResponse)
    case json(JSONValue)
    case dynamicToolCall(DynamicToolCallResponse)
    case userInput(ToolRequestUserInputResponse)
    case mcpElicitation(McpServerElicitationRequestResponse)
    case permissionsApproval(PermissionsRequestApprovalResponse)
    case authTokensRefresh(ChatgptAuthTokensRefreshResponse)
    case attestation(AttestationGenerateResponse)
    case currentTime(CurrentTimeReadResponse)
    case error(code: Int, message: String, data: JSONValue? = nil)

    var isError: Bool {
        if case .error = self { return true }
        return false
    }

    func wireJSON() throws -> JSONValue {
        switch self {
        case .approval(let decision):
            return .object(["decision": .string(decision == .approve ? "accept" : "decline")])
        case .commandExecutionApproval(let response):
            var object = response.additionalFields
            object["decision"] = try encodeJSONValue(response.decision)
            return .object(object)
        case .fileChangeApproval(let response):
            var object = response.additionalFields
            object["decision"] = try encodeJSONValue(response.decision)
            return .object(object)
        case .dynamicToolCall(let response): return try encodeJSONValue(response)
        case .userInput(let response): return try encodeJSONValue(response)
        case .mcpElicitation(let response): return try encodeJSONValue(response)
        case .permissionsApproval(let response): return try encodeJSONValue(response)
        case .authTokensRefresh(let response): return try encodeJSONValue(response)
        case .attestation(let response): return try encodeJSONValue(response)
        case .currentTime(let response): return try encodeJSONValue(response)
        case .error(let code, let message, let data):
            var payload: JSONObject = ["code": .number(Double(code)), "message": .string(message)]
            if let data { payload["data"] = data }
            return .object(payload)
        case .json(let value):
            return value
        }
    }
}

public struct RunResult: Sendable, Hashable, Codable {
    public var finalResponse: String?
    public var items: [ThreadItem]
    public var usage: ThreadTokenUsage?

    public init(
        finalResponse: String?,
        items: [ThreadItem],
        usage: ThreadTokenUsage?
    ) {
        self.finalResponse = finalResponse
        self.items = items
        self.usage = usage
    }
}

public struct CodexConfig: Sendable {
    public typealias UserInputHandler = @Sendable (ToolRequestUserInputParams) async throws -> ToolRequestUserInputResponse
    public typealias McpElicitationHandler = @Sendable (McpServerElicitationRequestParams) async throws -> McpServerElicitationRequestResponse
    public typealias PermissionsApprovalHandler = @Sendable (PermissionsRequestApprovalParams) async throws -> PermissionsRequestApprovalResponse
    public typealias AuthTokensRefreshHandler = @Sendable (ChatgptAuthTokensRefreshParams) async throws -> ChatgptAuthTokensRefreshResponse
    public typealias AttestationHandler = @Sendable (AttestationGenerateParams) async throws -> AttestationGenerateResponse
    public typealias CurrentTimeHandler = @Sendable (CurrentTimeReadParams) async throws -> CurrentTimeReadResponse
    public typealias ServerRequestHandler = @Sendable (ServerRequest) async -> ServerRequestResult
    public typealias DynamicToolCallHandler = @Sendable (DynamicToolCallParams) async -> DynamicToolCallResponse
    public typealias CommandApprovalHandler = @Sendable (CommandApprovalRequest) async -> ApprovalDecision
    public typealias FileChangeApprovalHandler = @Sendable (FileChangeApprovalRequest) async -> ApprovalDecision
    public typealias CommandExecutionRequestApprovalHandler = @Sendable (CommandExecutionRequestApprovalParams) async throws -> CommandExecutionRequestApprovalResponse
    public typealias FileChangeRequestApprovalHandler = @Sendable (FileChangeRequestApprovalParams) async throws -> FileChangeRequestApprovalResponse

    public var codexPathOverride: String?
    public var launchArgsOverride: [String]?
    public var baseURL: String?
    public var apiKey: String?
    public var config: JSONObject?
    public var workingDirectory: String?
    public var environment: [String: String]?
    public var clientName: String
    public var clientTitle: String
    public var clientVersion: String
    public var experimentalAPI: Bool
    /// Opt into attestation for a generic handler. Dedicated handlers opt in automatically.
    public var requestAttestation: Bool
    /// Declare the `requiredHumanApproval` initialize capability: this client
    /// presents `humanCommand` approvals to a person and answers them only with
    /// `accept`, `decline` or `cancel`. Requires `experimentalAPI`. Off by
    /// default; only enable it when a human actually reviews each request.
    public var requiredHumanApproval: Bool
    /// Explicit MCP extension declarations, for example ["openai/form": .object([:])].
    public var mcpExtensions: JSONObject?
    /// A custom server request handler takes precedence over specialized handlers.
    public var serverRequestHandler: ServerRequestHandler?
    public var dynamicToolCallHandler: DynamicToolCallHandler?
    public var userInputHandler: UserInputHandler?
    public var mcpElicitationHandler: McpElicitationHandler?
    public var permissionsApprovalHandler: PermissionsApprovalHandler?
    public var authTokensRefreshHandler: AuthTokensRefreshHandler?
    public var attestationHandler: AttestationHandler?
    public var currentTimeHandler: CurrentTimeHandler?
    /// Typed command approval with every upstream decision. When set, it is
    /// used instead of `commandApprovalHandler`. Requests from older servers
    /// that omit `startedAtMs` are rejected with -32602 rather than approved
    /// through the simplified handler. For `kind == .humanCommand`, decisions
    /// other than `accept`, `decline` and `cancel` are not sent; the request
    /// gets a -32603 error instead. The generic `serverRequestHandler` is not
    /// filtered.
    public var commandExecutionRequestApprovalHandler: CommandExecutionRequestApprovalHandler?
    /// Typed file change approval; see `commandExecutionRequestApprovalHandler`.
    public var fileChangeRequestApprovalHandler: FileChangeRequestApprovalHandler?

    /// Simplified approval handlers, used when no typed or generic handler is set.
    public var commandApprovalHandler: CommandApprovalHandler
    public var fileChangeApprovalHandler: FileChangeApprovalHandler

    /// Buffer bounds for turn streams and the raw notification queue.
    var notificationBufferLimits = NotificationBufferLimits()

    public init(
        codexPathOverride: String? = nil,
        launchArgsOverride: [String]? = nil,
        baseURL: String? = nil,
        apiKey: String? = nil,
        config: JSONObject? = nil,
        workingDirectory: String? = nil,
        environment: [String: String]? = nil,
        clientName: String = "swift-codex",
        clientTitle: String = "swift-codex",
        clientVersion: String = "dev",
        experimentalAPI: Bool = true,
        requestAttestation: Bool = false,
        requiredHumanApproval: Bool = false,
        mcpExtensions: JSONObject? = nil,
        serverRequestHandler: ServerRequestHandler? = nil,
        dynamicToolCallHandler: DynamicToolCallHandler? = nil,
        userInputHandler: UserInputHandler? = nil,
        mcpElicitationHandler: McpElicitationHandler? = nil,
        permissionsApprovalHandler: PermissionsApprovalHandler? = nil,
        authTokensRefreshHandler: AuthTokensRefreshHandler? = nil,
        attestationHandler: AttestationHandler? = nil,
        currentTimeHandler: CurrentTimeHandler? = nil,
        commandExecutionRequestApprovalHandler: CommandExecutionRequestApprovalHandler? = nil,
        fileChangeRequestApprovalHandler: FileChangeRequestApprovalHandler? = nil,

        commandApprovalHandler: @escaping CommandApprovalHandler = { _ in .approve },
        fileChangeApprovalHandler: @escaping FileChangeApprovalHandler = { _ in .approve }
    ) {
        self.codexPathOverride = codexPathOverride
        self.launchArgsOverride = launchArgsOverride
        self.baseURL = baseURL
        self.apiKey = apiKey
        self.config = config
        self.workingDirectory = workingDirectory
        self.environment = environment
        self.clientName = clientName
        self.clientTitle = clientTitle
        self.clientVersion = clientVersion
        self.experimentalAPI = experimentalAPI
        self.requestAttestation = requestAttestation
        self.requiredHumanApproval = requiredHumanApproval
        self.mcpExtensions = mcpExtensions
        self.serverRequestHandler = serverRequestHandler
        self.dynamicToolCallHandler = dynamicToolCallHandler
        self.userInputHandler = userInputHandler
        self.mcpElicitationHandler = mcpElicitationHandler
        self.permissionsApprovalHandler = permissionsApprovalHandler
        self.authTokensRefreshHandler = authTokensRefreshHandler
        self.attestationHandler = attestationHandler
        self.currentTimeHandler = currentTimeHandler
        self.commandExecutionRequestApprovalHandler = commandExecutionRequestApprovalHandler
        self.fileChangeRequestApprovalHandler = fileChangeRequestApprovalHandler

        self.commandApprovalHandler = commandApprovalHandler
        self.fileChangeApprovalHandler = fileChangeApprovalHandler
    }
}

public struct CodexNotification: Sendable, Hashable, Codable {
    public var method: String
    public var payload: CodexNotificationPayload
    public var rawParams: JSONValue

    init(method: String, params: JSONValue) {
        self.method = method
        self.rawParams = params
        self.payload = (try? CodexNotificationPayload(method: method, params: params))
            ?? .unknown(method: method, rawJSON: params)
    }

    public var threadID: String? {
        payload.threadID
    }

    public var turnID: String? {
        payload.turnID
    }

    var itemID: String? {
        rawParams.objectValue?["item"]?.objectValue?.stringValue(forKey: "id")
    }

    var itemType: String? {
        rawParams.objectValue?["item"]?.objectValue?.stringValue(forKey: "type")
    }
}

public actor CodexRPCClient {
    private let config: CodexConfig
    private let logger: Logger
    private let transport: CodexRPCTransport
    private var initializePayload: InitializeResponse?
    private var activeTurnConsumer: String?

    public init(config: CodexConfig = .init(), logger: Logger) {
        self.config = config
        self.logger = logger.codexScope("rpc")
        self.transport = CodexRPCTransport(config: config, logger: logger.codexScope("transport"))
    }

    public init(config: CodexConfig = .init()) {
        self.init(config: config, logger: Codex.defaultLogger())
    }

    public func start() async throws {
        try await transport.startProcess()
    }

    public func initialize() async throws -> InitializeResponse {
        if let initializePayload {
            return initializePayload
        }

        if config.requiredHumanApproval && !config.experimentalAPI {
            throw CodexError.invalidConfig("requiredHumanApproval requires experimentalAPI")
        }
        logger.info("Initializing Codex RPC client")
        try await start()
        var capabilities: JSONObject = ["experimentalApi": .bool(config.experimentalAPI)]
        if config.requestAttestation || config.attestationHandler != nil {
            capabilities["requestAttestation"] = true
        }
        if config.requiredHumanApproval { capabilities["requiredHumanApproval"] = true }
        if let extensions = config.mcpExtensions { capabilities["extensions"] = .object(extensions) }
        let payload = try await request(
            "initialize",
            params: [
                "clientInfo": .object([
                    "name": .string(config.clientName),
                    "title": .string(config.clientTitle),
                    "version": .string(config.clientVersion),
                ]),
                "capabilities": .object(capabilities),
            ],
            responseType: InitializeResponse.self
        )
        let normalized = try normalizedInitializePayload(payload, logger: logger)
        try await notify("initialized")
        initializePayload = normalized
        logger.info(
            "Initialized Codex RPC client",
            metadata: [
                "server_name": normalized.serverInfo?.name.map(Logger.MetadataValue.string),
                "server_version": normalized.serverInfo?.version.map(Logger.MetadataValue.string),
            ].compactMapValues { $0 }
        )
        return normalized
    }

    public func metadata() -> InitializeResponse? {
        initializePayload
    }

    public func close() async {
        logger.info("Closing Codex RPC client")
        await transport.close()
        initializePayload = nil
        activeTurnConsumer = nil
    }

    public func request<T: Decodable>(
        _ method: String,
        params: JSONObject = [:],
        responseType: T.Type,
        requestID: String? = nil
    ) async throws -> T {
        try await start()
        let value = try await transport.request(method: method, params: params, requestID: requestID)
        return try decodeResponse(T.self, from: value)
    }

    public func notify(_ method: String, params: JSONObject = [:]) async throws {
        try await start()
        try await transport.notify(method: method, params: params)
    }

    /// Returns the next notification from the raw queue.
    ///
    /// The raw queue receives a copy of every notification, independently of
    /// turn streams. Unread notifications are bounded; if older ones were
    /// dropped, this throws `CodexError.notificationBacklogOverflow` once.
    public func nextNotification() async throws -> CodexNotification {
        try await transport.nextNotification()
    }

    /// Streams the notifications of one turn, identified by thread and turn ID.
    ///
    /// Notifications received since this client processed the turn's
    /// `turn/start` response are replayed first, so a turn that already
    /// completed still yields its full history. Turn streams for different
    /// turns run independently on the same client, and do not consume the raw
    /// `nextNotification()` queue. Thread-scoped notifications without a turn
    /// ID are delivered to every open turn of that thread; notifications
    /// without a thread ID are only available from `nextNotification()`.
    ///
    /// Only one stream per turn may be active at a time. A stream that ends
    /// before `turn/completed` releases the turn, and a later stream replays
    /// the turn from its start. The stream finishes after `turn/completed`
    /// and throws if the transport closes first.
    public func turnStream(threadID: String, turnID: String) async throws -> AsyncThrowingStream<CodexNotification, Error> {
        try Task.checkCancellation()
        let (stream, continuation) = AsyncThrowingStream.makeStream(of: CodexNotification.self)
        try await transport.attachTurnStream(TurnKey(threadID: threadID, turnID: turnID), continuation: continuation)
        return stream
    }

    @available(*, deprecated, message: "Turn streams are routed per thread and turn; CodexTurnHandle.stream() no longer uses this guard.")
    public func acquireTurnConsumer(turnID: String) throws {
        if let activeTurnConsumer {
            logger.warning(
                "Attempted to acquire a second active turn consumer",
                metadata: [
                    "active_turn_id": .string(activeTurnConsumer),
                    "requested_turn_id": .string(turnID),
                ]
            )
            throw CodexError.concurrentTurnConsumer(
                activeTurnID: activeTurnConsumer,
                requestedTurnID: turnID
            )
        }
        activeTurnConsumer = turnID
    }

    @available(*, deprecated, message: "Turn streams are routed per thread and turn; CodexTurnHandle.stream() no longer uses this guard.")
    public func releaseTurnConsumer(turnID: String) {
        guard activeTurnConsumer == turnID else {
            return
        }
        activeTurnConsumer = nil
    }

    public func threadStart(options: ThreadOptions = .init()) async throws -> ThreadStartResponse {
        var params = try makeThreadStartParams(options)
        if let tools = options.dynamicTools {
            params["dynamicTools"] = .array(try tools.map(encodeJSONValue))
        }
        return try await request("thread/start", params: params, responseType: ThreadStartResponse.self)
    }

    public func threadResume(threadID: String, options: ThreadOptions = .init()) async throws -> ThreadResumeResponse {
        guard options.dynamicTools == nil else {
            throw CodexError.invalidConfig("dynamicTools can only be registered with thread/start; resumed and forked threads inherit their saved tools")
        }
        var params = try makeThreadStartParams(options)
        params["threadId"] = .string(threadID)
        return try await request("thread/resume", params: params, responseType: ThreadResumeResponse.self)
    }

    public func threadList(options: ThreadListOptions = .init()) async throws -> ThreadListResponse {
        try await request("thread/list", params: try makeThreadListParams(options), responseType: ThreadListResponse.self)
    }

    public func threadRead(threadID: String, includeTurns: Bool = false) async throws -> ThreadReadResponse {
        try await request(
            "thread/read",
            params: [
                "threadId": .string(threadID),
                "includeTurns": .bool(includeTurns),
            ],
            responseType: ThreadReadResponse.self
        )
    }

    public func threadTurnsList(_ params: ThreadTurnsListParams) async throws -> ThreadTurnsListResponse {
        try await request(
            "thread/turns/list",
            params: encodeJSONObjectValue(params, context: "ThreadTurnsListParams"),
            responseType: ThreadTurnsListResponse.self
        )
    }

    /// Reads one metadata page. Requires the server's experimental API capability.
    public func threadMetadataList(_ params: ThreadMetadataListParams) async throws -> ThreadMetadataListResponse {
        try await request(
            "thread/metadata/list",
            params: encodeJSONObjectValue(params, context: "ThreadMetadataListParams"),
            responseType: ThreadMetadataListResponse.self
        )
    }

    /// Setting output deferral flags requires the server's experimental API capability.
    public func threadItemsList(_ params: ThreadItemsListParams) async throws -> ThreadItemsListResponse {
        try await request(
            "thread/items/list",
            params: encodeJSONObjectValue(params, context: "ThreadItemsListParams"),
            responseType: ThreadItemsListResponse.self
        )
    }

    public func threadFork(threadID: String, options: ThreadOptions = .init()) async throws -> ThreadForkResponse {
        guard options.dynamicTools == nil else {
            throw CodexError.invalidConfig("dynamicTools can only be registered with thread/start; resumed and forked threads inherit their saved tools")
        }
        var params = try makeThreadStartParams(options)
        params["threadId"] = .string(threadID)
        return try await request("thread/fork", params: params, responseType: ThreadForkResponse.self)
    }

    public func threadArchive(threadID: String) async throws -> ThreadArchiveResponse {
        try await request("thread/archive", params: ["threadId": .string(threadID)], responseType: ThreadArchiveResponse.self)
    }

    public func threadUnarchive(threadID: String) async throws -> ThreadUnarchiveResponse {
        try await request("thread/unarchive", params: ["threadId": .string(threadID)], responseType: ThreadUnarchiveResponse.self)
    }

    public func threadDelete(threadID: String) async throws -> ThreadDeleteResponse {
        try await request("thread/delete", params: ["threadId": .string(threadID)], responseType: ThreadDeleteResponse.self)
    }

    public func threadAttachmentAdd(
        _ params: ThreadAttachmentAddParams
    ) async throws -> ThreadAttachmentAddResponse {
        try await request(
            "thread/attachment/add",
            params: encodeJSONObjectValue(params, context: "ThreadAttachmentAddParams"),
            responseType: ThreadAttachmentAddResponse.self
        )
    }

    public func threadAttachmentList(
        _ params: ThreadAttachmentListParams
    ) async throws -> ThreadAttachmentListResponse {
        try await request(
            "thread/attachment/list",
            params: encodeJSONObjectValue(params, context: "ThreadAttachmentListParams"),
            responseType: ThreadAttachmentListResponse.self
        )
    }

    public func threadAttachmentRemove(
        _ params: ThreadAttachmentRemoveParams
    ) async throws -> ThreadAttachmentRemoveResponse {
        try await request(
            "thread/attachment/remove",
            params: encodeJSONObjectValue(params, context: "ThreadAttachmentRemoveParams"),
            responseType: ThreadAttachmentRemoveResponse.self
        )
    }

    public func threadSetName(threadID: String, name: String) async throws -> ThreadSetNameResponse {
        try await request(
            "thread/name/set",
            params: [
                "threadId": .string(threadID),
                "name": .string(name),
            ],
            responseType: ThreadSetNameResponse.self
        )
    }

    public func threadCompact(threadID: String) async throws -> ThreadCompactStartResponse {
        try await request(
            "thread/compact/start",
            params: ["threadId": .string(threadID)],
            responseType: ThreadCompactStartResponse.self
        )
    }

    public func threadGoalSet(
        threadID: String,
        objective: String? = nil,
        status: ThreadGoalStatus? = nil,
        tokenBudget: Int64? = nil,
        origin: ThreadGoalMutationOrigin? = nil
    ) async throws -> ThreadGoalSetResponse {
        var params: JSONObject = ["threadId": .string(threadID)]
        if let objective {
            params["objective"] = .string(objective)
        }
        if let status {
            params["status"] = try encodeJSONValue(status)
        }
        if let tokenBudget {
            params["tokenBudget"] = .number(Double(tokenBudget))
        }
        if let origin {
            params["origin"] = try encodeJSONValue(origin)
        }
        return try await request("thread/goal/set", params: params, responseType: ThreadGoalSetResponse.self)
    }

    public func threadGoalGet(threadID: String) async throws -> ThreadGoalGetResponse {
        try await request("thread/goal/get", params: ["threadId": .string(threadID)], responseType: ThreadGoalGetResponse.self)
    }

    public func threadGoalClear(
        threadID: String,
        origin: ThreadGoalMutationOrigin? = nil
    ) async throws -> ThreadGoalClearResponse {
        var params: JSONObject = ["threadId": .string(threadID)]
        if let origin {
            params["origin"] = try encodeJSONValue(origin)
        }
        return try await request("thread/goal/clear", params: params, responseType: ThreadGoalClearResponse.self)
    }

    public func turnStart(
        threadID: String,
        input: [InputItem],
        options: TurnOptions = .init()
    ) async throws -> TurnStartResponse {
        try await request(
            "turn/start",
            params: try makeTurnStartParams(threadID: threadID, input: input, options: options),
            responseType: TurnStartResponse.self
        )
    }

    public func turnSteer(
        threadID: String,
        expectedTurnID: String,
        input: [InputItem]
    ) async throws -> TurnSteerResponse {
        try await request(
            "turn/steer",
            params: [
                "threadId": .string(threadID),
                "expectedTurnId": .string(expectedTurnID),
                "input": .array(input.map(\.jsonValue)),
            ],
            responseType: TurnSteerResponse.self
        )
    }

    public func turnInterrupt(threadID: String, turnID: String) async throws -> TurnInterruptResponse {
        try await request(
            "turn/interrupt",
            params: [
                "threadId": .string(threadID),
                "turnId": .string(turnID),
            ],
            responseType: TurnInterruptResponse.self
        )
    }

    public func modelList(includeHidden: Bool = false) async throws -> ModelListResponse {
        try await request(
            "model/list",
            params: ["includeHidden": .bool(includeHidden)],
            responseType: ModelListResponse.self
        )
    }

    public func accountRateLimitsRead(
        params: GetAccountRateLimitsParams? = nil
    ) async throws -> GetAccountRateLimitsResponse {
        try await request(
            "account/rateLimits/read",
            params: params.map { try encodeJSONObjectValue($0, context: "GetAccountRateLimitsParams") } ?? [:],
            responseType: GetAccountRateLimitsResponse.self
        )
    }

    public func accountTokenUsageRead() async throws -> GetAccountTokenUsageResponse {
        try await request("account/tokenUsage/read", responseType: GetAccountTokenUsageResponse.self)
    }

    public func accountWorkspaceMessagesRead() async throws -> GetWorkspaceMessagesResponse {
        try await request("account/workspaceMessages/read", responseType: GetWorkspaceMessagesResponse.self)
    }

    public func externalAgentConfigImportHistoriesRead() async throws -> ExternalAgentConfigImportHistoriesReadResponse {
        try await request(
            "externalAgentConfig/import/readHistories",
            responseType: ExternalAgentConfigImportHistoriesReadResponse.self
        )
    }

    public func skillsExtraRootsSet(_ extraRoots: [String]) async throws -> SkillsExtraRootsSetResponse {
        try await request(
            "skills/extraRoots/set",
            params: ["extraRoots": .array(extraRoots.map(JSONValue.string))],
            responseType: SkillsExtraRootsSetResponse.self
        )
    }

    public func pluginList() async throws -> PluginListResponse {
        try await request("plugin/list", responseType: PluginListResponse.self)
    }

    private func makeThreadStartParams(_ options: ThreadOptions) throws -> JSONObject {
        var params: JSONObject = [:]
        if let approvalPolicy = options.approvalPolicy {
            params["approvalPolicy"] = try encodeJSONValue(approvalPolicy)
        }
        if let approvalsReviewer = options.approvalsReviewer {
            params["approvalsReviewer"] = try encodeJSONValue(approvalsReviewer)
        }
        if let baseInstructions = options.baseInstructions {
            params["baseInstructions"] = .string(baseInstructions)
        }
        if let config = mergedConfig(with: options.config) {
            params["config"] = .object(config)
        }
        if let cwd = options.cwd {
            params["cwd"] = .string(cwd)
        }
        if let developerInstructions = options.developerInstructions {
            params["developerInstructions"] = .string(developerInstructions)
        }
        if let ephemeral = options.ephemeral {
            params["ephemeral"] = .bool(ephemeral)
        }
        if let model = options.model {
            params["model"] = .string(model)
        }
        if let modelProvider = options.modelProvider {
            params["modelProvider"] = .string(modelProvider)
        }
        if let personality = options.personality {
            params["personality"] = try encodeJSONValue(personality)
        }
        if let sandbox = options.sandboxPreset?.threadMode ?? options.sandbox {
            params["sandbox"] = try encodeJSONValue(sandbox)
        }
        if let serviceName = options.serviceName {
            params["serviceName"] = .string(serviceName)
        }
        if let serviceTier = options.serviceTier {
            params["serviceTier"] = try encodeJSONValue(serviceTier)
        }
        if let sessionStartSource = options.sessionStartSource {
            params["sessionStartSource"] = try encodeJSONValue(sessionStartSource)
        }
        return params
    }

    private func makeThreadListParams(_ options: ThreadListOptions) throws -> JSONObject {
        var params: JSONObject = [:]
        if let archived = options.archived {
            params["archived"] = .bool(archived)
        }
        if let cursor = options.cursor {
            params["cursor"] = .string(cursor)
        }
        if let currentAccountOnly = options.currentAccountOnly {
            params["currentAccountOnly"] = .bool(currentAccountOnly)
        }
        if let cwd = options.cwd {
            params["cwd"] = try encodeJSONValue(cwd)
        }
        if let includedThreadIDs = options.includedThreadIDs {
            params["includedThreadIds"] = .array(includedThreadIDs.map(JSONValue.string))
        }
        if let excludedThreadIDs = options.excludedThreadIDs {
            params["excludedThreadIds"] = .array(excludedThreadIDs.map(JSONValue.string))
        }
        if let limit = options.limit {
            params["limit"] = .number(Double(limit))
        }
        if let modelProviders = options.modelProviders {
            params["modelProviders"] = .array(modelProviders.map(JSONValue.string))
        }
        if let searchTerm = options.searchTerm {
            params["searchTerm"] = .string(searchTerm)
        }
        if let sortDirection = options.sortDirection {
            params["sortDirection"] = try encodeJSONValue(sortDirection)
        }
        if let sortKey = options.sortKey {
            params["sortKey"] = try encodeJSONValue(sortKey)
        }
        if let sourceKinds = options.sourceKinds {
            params["sourceKinds"] = .array(try sourceKinds.map(encodeJSONValue))
        }
        if let useStateDBOnly = options.useStateDBOnly {
            params["useStateDbOnly"] = .bool(useStateDBOnly)
        }
        return params
    }

    private func makeTurnStartParams(threadID: String, input: [InputItem], options: TurnOptions) throws -> JSONObject {
        var params: JSONObject = [
            "threadId": .string(threadID),
            "input": .array(input.map(\.jsonValue)),
        ]
        if let approvalPolicy = options.approvalPolicy {
            params["approvalPolicy"] = try encodeJSONValue(approvalPolicy)
        }
        if let approvalsReviewer = options.approvalsReviewer {
            params["approvalsReviewer"] = try encodeJSONValue(approvalsReviewer)
        }
        if let cyberAccessProgram = options.cyberAccessProgram {
            params["cyberAccessProgram"] = try encodeJSONValue(cyberAccessProgram)
        }
        if let cwd = options.cwd {
            params["cwd"] = .string(cwd)
        }
        if let effort = options.effort {
            params["effort"] = try encodeJSONValue(effort)
        }
        if let model = options.model {
            params["model"] = .string(model)
        }
        if let outputSchema = options.outputSchema {
            params["outputSchema"] = .object(outputSchema)
        }
        if let parentTurnID = options.parentTurnID {
            params["parentTurnId"] = .string(parentTurnID)
        }
        if let rootTurnID = options.rootTurnID {
            params["rootTurnId"] = .string(rootTurnID)
        }
        if let personality = options.personality {
            params["personality"] = try encodeJSONValue(personality)
        }
        if let sandboxPolicy = options.sandbox?.turnPolicy ?? options.sandboxPolicy {
            params["sandboxPolicy"] = try encodeJSONValue(sandboxPolicy)
        }
        if let serviceTier = options.serviceTier {
            params["serviceTier"] = try encodeJSONValue(serviceTier)
        }
        if let summary = options.summary {
            params["summary"] = try encodeJSONValue(summary)
        }
        return params
    }

    private func mergedConfig(with overrides: JSONObject?) -> JSONObject? {
        var merged = config.config ?? [:]
        if let baseURL = config.baseURL {
            merged["openai_base_url"] = .string(baseURL)
        }
        if let overrides {
            for (key, value) in overrides {
                merged[key] = value
            }
        }
        return merged.isEmpty ? nil : merged
    }
}

public actor Codex {
    private let client: CodexRPCClient
    private let initializePayload: InitializeResponse
    private let logger: Logger

    public init(config: CodexConfig = .init(), logger: Logger) async throws {
        self.logger = logger.codexScope("codex")
        let client = CodexRPCClient(config: config, logger: logger)
        self.client = client
        self.initializePayload = try await client.initialize()
        self.logger.info("Codex session ready")
    }

    public init(config: CodexConfig = .init()) async throws {
        try await self.init(config: config, logger: Self.defaultLogger())
    }

    public static func defaultLogger() -> Logger {
        CodexLogging.makeDefaultLogger()
    }

    public static func defaultLogger(label: String) -> Logger {
        CodexLogging.makeDefaultLogger(label: label)
    }

    deinit {
        let client = self.client
        Task {
            await client.close()
        }
    }

    public func metadata() -> InitializeResponse {
        initializePayload
    }

    public func close() async {
        logger.info("Closing Codex session")
        await client.close()
    }

    public func startThread(options: ThreadOptions = .init()) async throws -> CodexThread {
        let response = try await client.threadStart(options: options)
        logger.info("Started thread", metadata: ["thread_id": .string(response.thread.id)])
        return CodexThread(
            client: client,
            id: response.thread.id,
            logger: logger.codexScope("thread", metadata: ["thread_id": .string(response.thread.id)])
        )
    }

    public func resumeThread(id: String, options: ThreadOptions = .init()) async throws -> CodexThread {
        let response = try await client.threadResume(threadID: id, options: options)
        logger.info("Resumed thread", metadata: ["thread_id": .string(response.thread.id)])
        return CodexThread(
            client: client,
            id: response.thread.id,
            logger: logger.codexScope("thread", metadata: ["thread_id": .string(response.thread.id)])
        )
    }

    public func forkThread(id: String, options: ThreadOptions = .init()) async throws -> CodexThread {
        let response = try await client.threadFork(threadID: id, options: options)
        logger.info("Forked thread", metadata: ["thread_id": .string(response.thread.id)])
        return CodexThread(
            client: client,
            id: response.thread.id,
            logger: logger.codexScope("thread", metadata: ["thread_id": .string(response.thread.id)])
        )
    }

    public func listThreads(options: ThreadListOptions = .init()) async throws -> ThreadListResponse {
        try await client.threadList(options: options)
    }

    public func archiveThread(id: String) async throws -> ThreadArchiveResponse {
        let response = try await client.threadArchive(threadID: id)
        logger.info("Archived thread", metadata: ["thread_id": .string(id)])
        return response
    }

    public func unarchiveThread(id: String) async throws -> CodexThread {
        let response = try await client.threadUnarchive(threadID: id)
        logger.info("Unarchived thread", metadata: ["thread_id": .string(response.thread.id)])
        return CodexThread(
            client: client,
            id: response.thread.id,
            logger: logger.codexScope("thread", metadata: ["thread_id": .string(response.thread.id)])
        )
    }

    public func deleteThread(id: String) async throws -> ThreadDeleteResponse {
        let response = try await client.threadDelete(threadID: id)
        logger.info("Deleted thread", metadata: ["thread_id": .string(id)])
        return response
    }

    public func models(includeHidden: Bool = false) async throws -> ModelListResponse {
        try await client.modelList(includeHidden: includeHidden)
    }

    public func plugins() async throws -> PluginListResponse {
        try await client.pluginList()
    }
}

public struct CodexThread: Sendable {
    private let client: CodexRPCClient
    private let logger: Logger
    public let id: String

    init(client: CodexRPCClient, id: String, logger: Logger) {
        self.client = client
        self.id = id
        self.logger = logger
    }

    public func run(_ input: String, options: TurnOptions = .init()) async throws -> RunResult {
        try await run(.text(input), options: options)
    }

    public func run(_ input: InputItem, options: TurnOptions = .init()) async throws -> RunResult {
        try await run([input], options: options)
    }

    public func run(_ input: [InputItem], options: TurnOptions = .init()) async throws -> RunResult {
        logger.info("Running turn", metadata: ["thread_id": .string(id)])
        let handle = try await turn(input, options: options)
        let stream = try await handle.stream()
        var completedTurn: Turn?
        var usage: ThreadTokenUsage?
        var items: [ThreadItem] = []

        for try await notification in stream {
            switch notification.payload {
            case .itemCompleted(let payload):
                if payload.threadId == id, payload.turnId == handle.id {
                    items.append(payload.item)
                }
            case .threadTokenUsageUpdated(let payload):
                if payload.threadId == id, payload.turnId == handle.id {
                    usage = payload.tokenUsage
                }
            case .turnCompleted(let payload):
                if payload.threadId == id, payload.turn.id == handle.id {
                    completedTurn = payload.turn
                }
            default:
                break
            }
        }

        try Task.checkCancellation()
        guard let completedTurn else {
            logger.error("Turn run did not receive completion event", metadata: ["thread_id": .string(id)])
            throw CodexError.invalidResponse("turn completed event not received")
        }
        if completedTurn.status == .failed {
            logger.error(
                "Turn run failed",
                metadata: [
                    "thread_id": .string(id),
                    "turn_id": .string(handle.id),
                ]
            )
            throw CodexError.turnFailed(completedTurn.error?.message ?? "turn failed")
        }

        logger.info(
            "Turn run completed",
            metadata: [
                "thread_id": .string(id),
                "turn_id": .string(handle.id),
            ]
        )
        return RunResult(
            finalResponse: finalAssistantResponse(from: items),
            items: items,
            usage: usage
        )
    }

    public func turn(_ input: String, options: TurnOptions = .init()) async throws -> CodexTurnHandle {
        try await turn([.text(input)], options: options)
    }

    public func turn(_ input: InputItem, options: TurnOptions = .init()) async throws -> CodexTurnHandle {
        try await turn([input], options: options)
    }

    public func turn(_ input: [InputItem], options: TurnOptions = .init()) async throws -> CodexTurnHandle {
        let response = try await client.turnStart(threadID: id, input: input, options: options)
        logger.info(
            "Started turn",
            metadata: [
                "thread_id": .string(id),
                "turn_id": .string(response.turn.id),
            ]
        )
        return CodexTurnHandle(
            client: client,
            threadID: id,
            id: response.turn.id,
            logger: logger.codexScope("turn", metadata: [
                "thread_id": .string(id),
                "turn_id": .string(response.turn.id),
            ])
        )
    }

    public func read(includeTurns: Bool = false) async throws -> ThreadReadResponse {
        try await client.threadRead(threadID: id, includeTurns: includeTurns)
    }

    /// Reads one page of stored turns. Use the returned cursor to continue.
    public func listTurns(
        cursor: String? = nil,
        itemsView: TurnItemsView? = nil,
        limit: Int? = nil,
        sortDirection: SortDirection? = nil
    ) async throws -> ThreadTurnsListResponse {
        try await client.threadTurnsList(.init(
            cursor: cursor, itemsView: itemsView, limit: limit, sortDirection: sortDirection, threadId: id
        ))
    }

    /// Continues a saved metadata page. Keep the same turn scope when passing a cursor.
    /// Requires the server's experimental API capability.
    public func listTurnMetadata(
        turnID: String? = nil,
        cursor: String? = nil,
        limit: Int? = nil
    ) async throws -> ThreadMetadataListResponse {
        try await client.threadMetadataList(.init(
            cursor: cursor, limit: limit, threadId: id, turnId: turnID
        ))
    }

    /// Reads one page of stored items. An item anchor requires the ID of its visible turn.
    public func listItems(
        turnID: String? = nil,
        cursor: ThreadItemsListCursor? = nil,
        limit: Int? = nil,
        sortDirection: SortDirection? = nil
    ) async throws -> ThreadItemsListResponse {
        try await client.threadItemsList(.init(
            cursor: cursor, limit: limit, sortDirection: sortDirection, threadId: id, turnId: turnID
        ))
    }

    public func setName(_ name: String) async throws -> ThreadSetNameResponse {
        try await client.threadSetName(threadID: id, name: name)
    }

    public func compact() async throws -> ThreadCompactStartResponse {
        try await client.threadCompact(threadID: id)
    }

    public func setGoal(
        objective: String? = nil,
        status: ThreadGoalStatus? = nil,
        tokenBudget: Int64? = nil,
        origin: ThreadGoalMutationOrigin? = nil
    ) async throws -> ThreadGoalSetResponse {
        try await client.threadGoalSet(
            threadID: id,
            objective: objective,
            status: status,
            tokenBudget: tokenBudget,
            origin: origin
        )
    }

    public func goal() async throws -> ThreadGoalGetResponse {
        try await client.threadGoalGet(threadID: id)
    }

    public func clearGoal(origin: ThreadGoalMutationOrigin? = nil) async throws -> ThreadGoalClearResponse {
        try await client.threadGoalClear(threadID: id, origin: origin)
    }
}

public struct CodexTurnHandle: Sendable {
    private let client: CodexRPCClient
    private let threadID: String
    private let logger: Logger
    public let id: String

    init(client: CodexRPCClient, threadID: String, id: String, logger: Logger) {
        self.client = client
        self.threadID = threadID
        self.id = id
        self.logger = logger
    }

    public func steer(_ input: String) async throws -> TurnSteerResponse {
        try await steer(.text(input))
    }

    public func steer(_ input: InputItem) async throws -> TurnSteerResponse {
        let response = try await client.turnSteer(threadID: threadID, expectedTurnID: id, input: [input])
        logger.info("Steered turn")
        return response
    }

    public func steer(_ input: [InputItem]) async throws -> TurnSteerResponse {
        let response = try await client.turnSteer(threadID: threadID, expectedTurnID: id, input: input)
        logger.info("Steered turn")
        return response
    }

    public func interrupt() async throws -> TurnInterruptResponse {
        let response = try await client.turnInterrupt(threadID: threadID, turnID: id)
        logger.info("Interrupted turn")
        return response
    }

    /// Streams this turn's notifications. See `CodexRPCClient.turnStream(threadID:turnID:)`.
    public func stream() async throws -> AsyncThrowingStream<CodexNotification, Error> {
        logger.debug("Starting turn stream")
        return try await client.turnStream(threadID: threadID, turnID: id)
    }

    public func run() async throws -> Turn {
        let stream = try await stream()
        var completedTurn: Turn?
        for try await notification in stream {
            if case .turnCompleted(let payload) = notification.payload, payload.threadId == threadID, payload.turn.id == id {
                completedTurn = payload.turn
            }
        }
        try Task.checkCancellation()
        guard let completedTurn else {
            logger.error("Turn completion event not received")
            throw CodexError.invalidResponse("turn completed event not received")
        }
        logger.info("Turn finished")
        return completedTurn
    }
}

public func isRetryableError(_ error: any Error) -> Bool {
    guard let error = error as? CodexError else {
        return false
    }
    switch error {
    case .serverBusy, .retryLimitExceeded:
        return true
    case .jsonRPCError(_, _, let data):
        return CodexRPCErrorMapper.isServerOverloaded(data)
    default:
        return false
    }
}

public func retryOnOverload<T: Sendable>(
    maxAttempts: Int = 3,
    initialDelaySeconds: Double = 0.25,
    maxDelaySeconds: Double = 2.0,
    operation: @escaping @Sendable () async throws -> T
) async throws -> T {
    precondition(maxAttempts > 0, "maxAttempts must be greater than zero")

    var attempt = 0
    var delay = initialDelaySeconds
    while true {
        attempt += 1
        do {
            return try await operation()
        } catch {
            guard attempt < maxAttempts, isRetryableError(error) else {
                throw error
            }
            let jitter = Double.random(in: 0.85 ... 1.15)
            let sleepSeconds = min(delay * jitter, maxDelaySeconds)
            try await Task.sleep(nanoseconds: UInt64(sleepSeconds * 1_000_000_000))
            delay = min(delay * 2, maxDelaySeconds)
        }
    }
}

private func decodeResponse<T: Decodable>(_ type: T.Type, from value: JSONValue) throws -> T {
    try decodeJSONValue(T.self, from: value)
}

private func normalizedInitializePayload(_ payload: InitializeResponse, logger: Logger) throws -> InitializeResponse {
    let userAgent = payload.userAgent?.trimmingCharacters(in: .whitespacesAndNewlines)
    var serverName = payload.serverInfo?.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    var serverVersion = payload.serverInfo?.version?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

    if (serverName.isEmpty || serverVersion.isEmpty), let userAgent, !userAgent.isEmpty {
        logger.warning("Falling back to userAgent to normalize initialize metadata")
        let parsed = splitUserAgent(userAgent)
        if serverName.isEmpty {
            serverName = parsed.name ?? ""
        }
        if serverVersion.isEmpty {
            serverVersion = parsed.version ?? ""
        }
    }

    guard !serverName.isEmpty, !serverVersion.isEmpty else {
        throw CodexError.missingMetadata
    }

    return InitializeResponse(
        serverInfo: ServerInfo(name: serverName, version: serverVersion),
        userAgent: userAgent?.isEmpty == false ? userAgent : nil,
        platformFamily: payload.platformFamily,
        platformOs: payload.platformOs,
        additionalFields: payload.additionalFields
    )
}

private func splitUserAgent(_ userAgent: String) -> (name: String?, version: String?) {
    let raw = userAgent.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !raw.isEmpty else {
        return (nil, nil)
    }
    if let separator = raw.firstIndex(of: "/") {
        let name = String(raw[..<separator])
        let version = String(raw[raw.index(after: separator)...])
        return (name.isEmpty ? nil : name, version.isEmpty ? nil : version)
    }

    let parts = raw.split(maxSplits: 1, whereSeparator: \.isWhitespace)
    if parts.count == 2 {
        let name = String(parts[0])
        let version = String(parts[1])
        return (name.isEmpty ? nil : name, version.isEmpty ? nil : version)
    }
    return (raw, nil)
}

private func finalAssistantResponse(from items: [ThreadItem]) -> String? {
    var lastUnknownPhase: String?

    for item in items.reversed() {
        guard case .agentMessage(let message) = item else {
            continue
        }
        if message.phase == .finalAnswer {
            return message.text
        }
        if message.phase == nil, lastUnknownPhase == nil {
            lastUnknownPhase = message.text
        }
    }

    return lastUnknownPhase
}

private extension InputItem {
    var jsonValue: JSONValue {
        switch self {
        case .text(let text):
            return .object([
                "type": .string("text"),
                "text": .string(text),
            ])
        case .image(let url):
            return .object([
                "type": .string("image"),
                "url": .string(url),
            ])
        case .localImage(let path):
            return .object([
                "type": .string("localImage"),
                "path": .string(path),
            ])
        case .skill(let name, let path):
            return .object([
                "type": .string("skill"),
                "name": .string(name),
                "path": .string(path),
            ])
        case .mention(let name, let path):
            return .object([
                "type": .string("mention"),
                "name": .string(name),
                "path": .string(path),
            ])
        }
    }
}

extension CodexRPCClient {
    /// Experimental. Supply a unique requestID to cancel the sample from another task.
    public func threadSample(_ params: ThreadSampleParams, requestID: String? = nil) async throws -> ThreadSampleResponse {
        let object = try encodeJSONObjectValue(params, context: "ThreadSampleParams")
        try await start()
        let value = try await transport.request(method: "thread/sample", params: object,
                                                requestID: requestID, cancelOnCancellation: "thread/sample/cancel")
        return try decodeResponse(ThreadSampleResponse.self, from: value)
    }

    /// Cancels the sample RPC identified by its JSON-RPC request ID, not a turn ID.
    public func threadSampleCancel(_ params: ThreadSampleCancelParams) async throws -> ThreadSampleCancelResponse {
        try await request("thread/sample/cancel", params: encodeJSONObjectValue(params, context: "ThreadSampleCancelParams"), responseType: ThreadSampleCancelResponse.self)
    }

    public func threadMemoryRead(_ params: ThreadMemoryReadParams) async throws -> ThreadMemoryReadResponse {
        try await request("thread/memory/read", params: encodeJSONObjectValue(params, context: "ThreadMemoryReadParams"), responseType: ThreadMemoryReadResponse.self)
    }

    public func gcpSetup(_ params: GcpSetupParams) async throws -> GcpSetupResponse {
        try await request("account/gcp/setup", params: encodeJSONObjectValue(params, context: "GcpSetupParams"), responseType: GcpSetupResponse.self)
    }

    /// Starts an experimental browser authorization for an additional ChatGPT login.
    public func accountSessionAdd(_ params: AccountSessionsAddParams = .init()) async throws -> AccountSessionsAddResponse {
        try await request("accountSession/add", params: encodeJSONObjectValue(params, context: "AccountSessionsAddParams"), responseType: AccountSessionsAddResponse.self)
    }

    public func accountSessionList(_ params: AccountSessionsListParams = .init()) async throws -> AccountSessionsResponse {
        try await request("accountSession/list", params: encodeJSONObjectValue(params, context: "AccountSessionsListParams"), responseType: AccountSessionsResponse.self)
    }

    public func accountSessionSwitch(_ params: AccountSessionsSwitchParams) async throws -> AccountSessionsSwitchResponse {
        try await request("accountSession/switch", params: encodeJSONObjectValue(params, context: "AccountSessionsSwitchParams"), responseType: AccountSessionsSwitchResponse.self)
    }

    public func feedbackSave(_ params: FeedbackSaveParams) async throws -> FeedbackSaveResponse {
        try await request("feedback/save", params: encodeJSONObjectValue(params, context: "FeedbackSaveParams"), responseType: FeedbackSaveResponse.self)
    }
}

extension Codex {
    public func gcpSetup(_ params: GcpSetupParams) async throws -> GcpSetupResponse {
        try await client.gcpSetup(params)
    }

    /// Returns the pending login ID and authorization URL for the caller to open.
    public func addAccountSession(_ params: AccountSessionsAddParams = .init()) async throws -> AccountSessionsAddResponse {
        try await client.accountSessionAdd(params)
    }

    public func accountSessions(_ params: AccountSessionsListParams = .init()) async throws -> AccountSessionsResponse {
        try await client.accountSessionList(params)
    }

    public func switchAccountSession(_ params: AccountSessionsSwitchParams) async throws -> AccountSessionsSwitchResponse {
        try await client.accountSessionSwitch(params)
    }

    public func saveFeedback(_ params: FeedbackSaveParams) async throws -> FeedbackSaveResponse {
        try await client.feedbackSave(params)
    }

    public func cancelSample(requestID: String) async throws -> ThreadSampleCancelResponse {
        try await client.threadSampleCancel(.init(requestId: .string(requestID)))
    }
}

extension CodexThread {
    /// The source must be loaded and its expected turn must no longer be active.
    public func sample(
        expectedTurnID: String,
        prompt: String,
        effort: ReasoningEffort? = nil,
        requestID: String? = nil
    ) async throws -> ThreadSampleResponse {
        try await client.threadSample(.init(effort: effort, expectedTurnId: expectedTurnID, prompt: prompt, threadId: id), requestID: requestID)
    }

    public func memory() async throws -> ThreadMemoryReadResponse {
        try await client.threadMemoryRead(.init(threadId: id))
    }
}
