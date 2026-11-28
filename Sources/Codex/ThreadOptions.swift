public struct ThreadOptions: Sendable, Hashable, Codable {
    public var approvalPolicy: AskForApproval?
    public var approvalsReviewer: ApprovalsReviewer?
    public var baseInstructions: String?
    public var config: JSONObject?
    public var cwd: String?
    public var developerInstructions: String?
    /// Experimental client tools registered on thread/start. Resume and fork inherit saved tools.
    public var dynamicTools: [DynamicToolSpec]?
    public var ephemeral: Bool?
    public var model: String?
    public var modelProvider: String?
    public var personality: Personality?
    public var sandbox: SandboxMode?
    public var sandboxPreset: Sandbox?
    public var serviceName: String?
    public var serviceTier: ServiceTier?
    public var sessionStartSource: ThreadStartSource?

    public init(
        approvalPolicy: AskForApproval? = nil,
        approvalsReviewer: ApprovalsReviewer? = nil,
        baseInstructions: String? = nil,
        config: JSONObject? = nil,
        cwd: String? = nil,
        developerInstructions: String? = nil,
        dynamicTools: [DynamicToolSpec]? = nil,
        ephemeral: Bool? = nil,
        model: String? = nil,
        modelProvider: String? = nil,
        personality: Personality? = nil,
        sandbox: SandboxMode? = nil,
        sandboxPreset: Sandbox? = nil,
        serviceName: String? = nil,
        serviceTier: ServiceTier? = nil,
        sessionStartSource: ThreadStartSource? = nil
    ) {
        self.approvalPolicy = approvalPolicy
        self.approvalsReviewer = approvalsReviewer
        self.baseInstructions = baseInstructions
        self.config = config
        self.cwd = cwd
        self.developerInstructions = developerInstructions
        self.dynamicTools = dynamicTools
        self.ephemeral = ephemeral
        self.model = model
        self.modelProvider = modelProvider
        self.personality = personality
        self.sandbox = sandbox
        self.sandboxPreset = sandboxPreset
        self.serviceName = serviceName
        self.serviceTier = serviceTier
        self.sessionStartSource = sessionStartSource
    }
}

public struct ThreadListOptions: Sendable, Hashable, Codable {
    public var archived: Bool?
    public var cursor: String?
    /// Show local history visible to the current ChatGPT account. The server defaults to false.
    public var currentAccountOnly: Bool?
    public var cwd: ThreadListCwdFilter?
    /// Restrict to up to 100 IDs before pagination; empty matches nothing. Repeat on each page.
    public var includedThreadIDs: [String]?
    /// Exclude up to 100 thread IDs before applying the limit; repeat on each page.
    public var excludedThreadIDs: [String]?
    public var limit: Int?
    public var modelProviders: [String]?
    public var searchTerm: String?
    public var sortDirection: SortDirection?
    public var sortKey: ThreadSortKey?
    public var sourceKinds: [ThreadSourceKind]?
    public var useStateDBOnly: Bool?

    public init(
        archived: Bool? = nil,
        cursor: String? = nil,
        currentAccountOnly: Bool? = nil,
        cwd: ThreadListCwdFilter? = nil,
        excludedThreadIDs: [String]? = nil,
        includedThreadIDs: [String]? = nil,
        limit: Int? = nil,
        modelProviders: [String]? = nil,
        searchTerm: String? = nil,
        sortDirection: SortDirection? = nil,
        sortKey: ThreadSortKey? = nil,
        sourceKinds: [ThreadSourceKind]? = nil,
        useStateDBOnly: Bool? = nil
    ) {
        self.archived = archived
        self.cursor = cursor
        self.currentAccountOnly = currentAccountOnly
        self.cwd = cwd
        self.excludedThreadIDs = excludedThreadIDs
        self.includedThreadIDs = includedThreadIDs
        self.limit = limit
        self.modelProviders = modelProviders
        self.searchTerm = searchTerm
        self.sortDirection = sortDirection
        self.sortKey = sortKey
        self.sourceKinds = sourceKinds
        self.useStateDBOnly = useStateDBOnly
    }
}

public enum ThreadListCwdFilter: Sendable, Hashable, Codable {
    case path(String)
    case paths([String])

    public init(from decoder: any Decoder) throws {
        if let value = try? String(from: decoder) {
            self = .path(value)
            return
        }
        self = .paths(try [String](from: decoder))
    }

    public func encode(to encoder: any Encoder) throws {
        switch self {
        case .path(let value):
            try value.encode(to: encoder)
        case .paths(let values):
            try values.encode(to: encoder)
        }
    }

    public var rawJSON: JSONValue {
        switch self {
        case .path(let value):
            return .string(value)
        case .paths(let values):
            return .array(values.map(JSONValue.string))
        }
    }
}
