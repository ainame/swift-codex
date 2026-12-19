# Changelog

All notable changes to this project should be documented in this file.

For upstream parity work, record both the Swift package version and the reviewed `openai/codex` basis. Keep detailed provenance in [`UPSTREAM.md`](UPSTREAM.md).

The format is based on Keep a Changelog and this project uses tags without a `v` prefix.

## [Unreleased]

### Added

- Start an additional ChatGPT browser authorization using experimental `Codex.addAccountSession` or `CodexRPCClient.accountSessionAdd`.
- Expose account-switching and workspace access metadata, persisted item revisions, and additional turn metadata records. Swift migration for exhaustive switches: handle the new `ThreadTurnMetadataRecord` variants and `CodexErrorInfo.gatewaySpendLimitExceeded`.
- Read saved turn metadata in summary history and continue it with the experimental `CodexThread.listTurnMetadata` or `CodexRPCClient.threadMetadataList` API.
- Expose sample text deltas and spend-control units in typed models. Swift migration for exhaustive switches: handle `CodexNotificationPayload.threadSampleTextDelta` and the new `PlanType` cases `.hcConsumption`, `.law`, and `.finserv`.

### Changed

- Sync focused raw app-server schema coverage to `rust-v0.179.0` at `def35dcf1e9d26e96d542cbe87d9db15d088cb6b`.
- **BREAKING**: `ImageGenerationInputImage.path` uses `LegacyAppPathString`. Convert explicit `AbsolutePathBuf` values with `LegacyAppPathString(rawValue: path.rawValue)`.

## [0.174.0] - 2026-12-09

### Added

- Support structured JSON and error responses for dynamic tool calls that advertise the new result format. [#41](https://github.com/ainame/swift-codex/pull/41)
- Expose image generation metadata, MCP server startup duration, and prompt wellbeing results in typed app-server models. [#41](https://github.com/ainame/swift-codex/pull/41)

### Changed

- Sync focused raw app-server schema coverage to `rust-v0.174.0` at `2d42293d1d32079068f1e4ed8aa70fdbf146ec01`. [#41](https://github.com/ainame/swift-codex/pull/41)
- Simplify the README around installation, a first conversation, and streaming. [#40](https://github.com/ainame/swift-codex/pull/40)

## [0.172.0] - 2026-11-28

### Added

- `ThreadListOptions.currentAccountOnly` on raw and high-level listing. [#39](https://github.com/ainame/swift-codex/pull/39)
- Typed spend-limit errors, model availability metadata and an optional model override for low-level thread sampling. [#39](https://github.com/ainame/swift-codex/pull/39)

### Changed

- Sync focused raw app-server schema coverage to `rust-v0.172.0` at `3d86e43b075adeba2193ec5c22ac92f55afd82e6`. [#39](https://github.com/ainame/swift-codex/pull/39)
- **Migration:** Replace the experimental realtime `sessionEndInputSaved` case and payload types with `sessionInputSaved` and its required `reason`. Older saved-input payloads decode as unknown JSON. Realtime item fields follow the server’s camelCase wire format. [#39](https://github.com/ainame/swift-codex/pull/39)

## [0.171.0] - 2026-11-21

### Added

- `ThreadListOptions.includedThreadIDs` on raw and high-level listing, preserving nil, empty and populated filters. [#38](https://github.com/ainame/swift-codex/pull/38)
- Typed partial search notifications and refreshed account, MCP, user-verification and realtime models. [#38](https://github.com/ainame/swift-codex/pull/38)

### Changed

- Sync focused raw app-server schema coverage to `rust-v0.171.0` at `ccf9be8cc458bd6b8336fe84d68d8893f2691a5e`. [#38](https://github.com/ainame/swift-codex/pull/38)
- **Migration:** `AgentMessageDisplay` is now a mode-based enum instead of an action struct; notification, realtime and error enums gain cases. Legacy display payloads remain accessible through raw JSON. [#38](https://github.com/ainame/swift-codex/pull/38)
- Retain `currentTime/read` handlers for older servers using pinned legacy schemas; fix generated enum identifiers for numeric string values. [#38](https://github.com/ainame/swift-codex/pull/38)

## [0.169.0] - 2026-11-14

### Added

- Typed turn and item history paging through the RPC client and `CodexThread`, with opaque cursors and exclusive item anchors. [#37](https://github.com/ainame/swift-codex/pull/37)

### Changed

- Sync to upstream `rust-v0.169.0` at `d32063f96c2dff1dc96af839b3952abb6acfeda4`. Refreshed generated models expose assistant moderation, completion token counts, gateway OAuth login IDs, inference-hook errors, and sampling during an in-progress turn. [#37](https://github.com/ainame/swift-codex/pull/37)
- **Migration**. Generated function-output audio models now use URL and file-ID enum branches. `CodexErrorInfo` gains `inferenceHookDenied`. [#37](https://github.com/ainame/swift-codex/pull/37)

## [0.167.0] - 2026-11-07

### Added

- Opt-in required human approval capability and one-time `humanCommand` checkpoint decisions. Generic handlers retain raw control. [#34](https://github.com/ainame/swift-codex/pull/34)
- Typed audio URL/file-ID inputs, thread-section change notifications with explicit null on section removal, and sampling `interruptOnCancel`, based on upstream `rust-v0.167.0` at `086ccc833bc9cf01024ad2dd6af7dbd421b6bf9a`. [#34](https://github.com/ainame/swift-codex/pull/34)

### Changed

- **Migration:** audio input models now use enum branches instead of URL-only structs. Approval kind and notification enums gain cases; `CommandExecutionApprovalKind` replaces `.unrecognized(String)` / `rawValue` with `.unknown(JSONValue)` / `rawJSON`. [#34](https://github.com/ainame/swift-codex/pull/34)
- Require `swift-subprocess` with `from: "1.0.0"` and migrate process I/O to its stable streaming API, including async executable lookup. The lockfile resolves 1.0.2. [#35](https://github.com/ainame/swift-codex/pull/35)
- Use toolchain-provided Swift Testing, removing the external `swift-testing` dependency and transitive `swift-syntax` dependency. [#36](https://github.com/ainame/swift-codex/pull/36)

## [0.166.0] - 2026-11-02

### Added

- Typed sampling/cancellation, memory, GCP setup, account-session switching and feedback APIs, plus dedicated user-input, MCP elicitation, permission, auth-refresh, attestation and time handlers. Generic server handlers retain precedence. [#32](https://github.com/ainame/swift-codex/pull/32)
- Full command/file approval metadata and decisions, including session approval, cancellation and policy amendments, with compatible simplified callbacks. [#32](https://github.com/ainame/swift-codex/pull/32)
- Typed file-ID and inline image-generation results, item lifecycle timestamps, native usage cost and process output-drain status, based on upstream `rust-v0.166.0` at `6ff1e1ca3b30fc8b914720681fcf5fe62e95f856`. [#32](https://github.com/ainame/swift-codex/pull/32)

### Changed

- Turn streams now run independently per thread and turn on one client, with early-event replay and an independent raw notification queue. One active consumer per turn remains the limit. [#32](https://github.com/ainame/swift-codex/pull/32)
- Server handlers run concurrently, allowing nested RPCs; cancellation, close and process resolution suppress late replies, and reopened clients are isolated from stale callbacks. Swift task cancellation also forwards sample cancellation. [#32](https://github.com/ainame/swift-codex/pull/32)
- **Migration:** image generation models use `.fileId(...)`/`.result(...)` branches, and hook source paths use `LegacyAppPathString`. New `ServerRequest`, `ServerRequestResult` and `CodexError` cases require exhaustive-switch updates. [#32](https://github.com/ainame/swift-codex/pull/32)
- Notification buffers are bounded and report overflow or unavailable replay explicitly. Unscoped notifications are raw-only; `acquireTurnConsumer`/`releaseTurnConsumer` are deprecated. [#32](https://github.com/ainame/swift-codex/pull/32)

### Fixed

- Typed outgoing requests, dynamic-tool schemas and thread/turn options throw encoding errors for nonfinite JSON instead of terminating the process. Rejected requests are not sent, and the client remains reusable. Direct generated `rawJSON` access retains its existing contract. [#33](https://github.com/ainame/swift-codex/pull/33)
- Malformed command/file approval parameters return JSON-RPC errors rather than reaching specialized handlers with empty IDs; older timestamp-free payloads remain supported by simplified and generic handlers. Invalid nested typed handler results produce request errors instead of trapping. [#32](https://github.com/ainame/swift-codex/pull/32)
- Generated nested unions preserve shared constraints and outer unknown fallbacks when nested branches do not recognize a payload. [#32](https://github.com/ainame/swift-codex/pull/32)

## [0.163.0] - 2026-10-17

### Added

- Added `ThreadListOptions.excludedThreadIDs` and typed `thread/readState/changed` notifications with revision tokens and read/unread positions. [#31](https://github.com/ainame/swift-codex/pull/31)

### Changed

- Updated the vendored upstream basis to `rust-v0.163.0` (`83086188ae0614bd882818ff1aa23f3194962012`). Experimental read-state mutation, item reads, fork prediction mode, and tool-output retention remain outside the Swift convenience APIs. [#31](https://github.com/ainame/swift-codex/pull/31)

## [0.162.1] - 2026-10-11

### Added

- Added experimental client-defined dynamic tools with function/namespace registration, typed async call handlers, and tool result models. [#30](https://github.com/ainame/swift-codex/pull/30)
- Added generated thread prediction notifications/results, partial-answer phases, turn root IDs, subagent model/reasoning metadata, MCP OAuth login IDs, and misalignment review targets. [#29](https://github.com/ainame/swift-codex/pull/29)
- Added per-turn cyber access selection and parent/root turn IDs to `TurnOptions`, plus optional mutation origin provenance to goal set/clear APIs. [#29](https://github.com/ainame/swift-codex/pull/29)

### Changed

- Audit all upstream RPCs and experimental request fields during sync, including existing deferred gaps and runtime support beyond generated models. [#30](https://github.com/ainame/swift-codex/pull/30)
- Updated the vendored upstream basis to `rust-v0.162.1` (`092d3acd6bec3e3a14bdc7e7a2810ab628ab759d`). Generated skill paths now use `LegacyAppPathString` instead of `AbsolutePathBuf`; callers using the old wrapper type must migrate. [#29](https://github.com/ainame/swift-codex/pull/29)

### Fixed

- Accept integer server request IDs and echo their JSON type; return a tool failure when no dynamic-tool handler is configured. [#30](https://github.com/ainame/swift-codex/pull/30)
- Kept unconstrained schema union branches in the existing `.unknown(JSONValue)` fallback, preserving unknown error decoding without introducing a redundant generated enum case. [#29](https://github.com/ainame/swift-codex/pull/29)

## [0.160.0] - 2026-10-03

### Added

- Synced generated error cases `flexUnavailable` and `tooManyDenials`, and plan type `promax`, from `rust-v0.160.0`. [#28](https://github.com/ainame/swift-codex/pull/28)

### Changed

- Updated the vendored upstream basis to `rust-v0.160.0` (`a956835d020762cb2b570053af06f643a11c0ecc`). Its stable schema omits plugin extension definitions, removing generated plugin extension types and the typed `PluginSummary.extensions` property. Unknown plugin fields still round-trip through `additionalFields`. [#28](https://github.com/ainame/swift-codex/pull/28)

## [0.157.1] - 2026-09-27

### Added

- Added typed low-level thread attachment add, list, and remove APIs, plus attachment and app-server notification models. [#26](https://github.com/ainame/swift-codex/pull/26)
- Added generated file-ID image sources, gateway OAuth notifications, model access programs, plugin extensions, MCP app UI, and thread disabled-plugin/collaboration metadata. [#27](https://github.com/ainame/swift-codex/pull/27)

### Changed

- Updated the vendored upstream basis to `rust-v0.157.1` (`36650394c5b38c2990ccf2a3457165ca3e9d9726`). Generated image input and tool-output image models now use URL/file-ID enum variants; generated realtime variants require their shared IDs. [#27](https://github.com/ainame/swift-codex/pull/27)

### Fixed

- Fixed generated model field-name collisions for schema fields named `payload`. [#26](https://github.com/ainame/swift-codex/pull/26)
- Preserved shared fields on nested object union branches and grouped branches with identical discriminators during generation. [#27](https://github.com/ainame/swift-codex/pull/27)

## [0.154.0] - 2026-09-15

### Added

- Added typed rate-limit capability parameters plus thread-originator and ordinary-usage availability metadata from `rust-v0.154.0`. [#25](https://github.com/ainame/swift-codex/pull/25)

### Changed

- Synced the vendored upstream checkout to `rust-v0.154.0` (`6b9826e3aa83b1a5947db50f4332cb9c65f1b340`) and refreshed generated Guardian action path types. [#25](https://github.com/ainame/swift-codex/pull/25)

## [0.153.4] - 2026-09-05

### Added

- Added generated v2 models for paginated thread metadata, async user-input questions, function-call output items, rate-limit metadata, and misalignment error details. [#24](https://github.com/ainame/swift-codex/pull/24)

### Changed

- Synced the vendored upstream checkout to `rust-v0.153.4` (`3d2ee51ca2d5db578f328aa75e20aa22c0197c9a`) and refreshed generated-model coverage and upstream provenance. [#24](https://github.com/ainame/swift-codex/pull/24)

## [0.150.1] - 2026-08-29

### Added

- Added generated v2 coverage for Bedrock access-key authentication, collaboration tool/status values, hook interruption, completed subagent activity, and `writeStdin` guardian approval actions. [#23](https://github.com/ainame/swift-codex/pull/23)

### Changed

- Synced the vendored upstream checkout to `rust-v0.150.1` (`90854393966b21e9ebfd21b122334eb09a20c93d`) and refreshed generated model coverage and upstream provenance. [#23](https://github.com/ainame/swift-codex/pull/23)
- Recorded the reviewed experimental realtime and MCP event-stream schema additions as outside the current Swift notification registry surface. [#23](https://github.com/ainame/swift-codex/pull/23)

## [0.149.0] - 2026-08-27

### Added

- Added generated v2 models for per-thread token usage, environment connection notifications, async agent-message delivery, multi-agent model versions, image-generation failure details, and thread project/section appearance metadata. [#22](https://github.com/ainame/swift-codex/pull/22)

### Changed

- Synced focused raw app-server schema parity through `rust-v0.149.0`, including new error and hook-handler enum cases plus refreshed notification and generated-model coverage. [#22](https://github.com/ainame/swift-codex/pull/22)
- Updated the vendored upstream checkout to `rust-v0.149.0` (`758ef40f50c1a458425c7cfbf1eb12cbc07af0b0`) and fixed notification generation for multiple methods sharing one payload type. [#22](https://github.com/ainame/swift-codex/pull/22)

## [0.147.0] - 2026-08-20

### Added

- Added generated v2 models for persistent thread sections, plugin eligibility and install metadata, model specialties, MCP read-only hints, image transparency, external-agent import titles, onboarding entrypoints, and new plan variants. [#21](https://github.com/ainame/swift-codex/pull/21)

### Changed

- Synced focused app-server schema additions through `rust-v0.147.0`, including section-aware thread metadata, refreshed plugin and model payloads, and updated legacy app path fields. [#21](https://github.com/ainame/swift-codex/pull/21)
- Updated the vendored upstream checkout to `rust-v0.147.0` (`be6e8eac029b183056b7e4402879f15d2c85f61b`) and refreshed generated model coverage and upstream provenance. [#21](https://github.com/ainame/swift-codex/pull/21)

## [0.146.0] - 2026-08-01

### Added

- Added generated v2 models for audio inputs, scheduled-task summaries, external-agent connector/import progress records, plugin/script attribution, and model safety-buffering, thread-deletion, and turn moderation-metadata notifications. [#20](https://github.com/ainame/swift-codex/pull/20)

### Changed

- Synced focused app-server schema additions through `rust-v0.146.0` and refreshed generated model fixtures, including the upstream removal of the MCP template ID. [#20](https://github.com/ainame/swift-codex/pull/20)
- Updated the vendored upstream checkout to `rust-v0.146.0` (`e363b08c9175ac1cbe5893615dd2cb9ddf95043b`) and refreshed upstream metadata and README status notes. [#20](https://github.com/ainame/swift-codex/pull/20)

## [0.144.1] - 2026-07-11

### Changed

- Synced focused app-server schema additions through `rust-v0.144.1`, including plugin app icon assets, npm plugin source records, plugin install policy source metadata, MCP startup failure reasons, MCP app context fields, auth-header mode, session-budget errors, and account rate-limit reset-credit details. [#18](https://github.com/ainame/swift-codex/pull/18)
- Updated the vendored upstream checkout to `rust-v0.144.1` (`44918ea10c0f99151c6710411b4322c2f5c96bea`) and refreshed generated v2 models, upstream metadata, README status notes, and generated-model coverage. [#18](https://github.com/ainame/swift-codex/pull/18)
- Updated the vendored upstream checkout to `rust-v0.142.5` (`26de83050b20f7e0ee211b9739e52ae00ce8032a`) as an intermediate metadata-only sync before the `rust-v0.144.1` release. [#17](https://github.com/ainame/swift-codex/pull/17)

## [0.142.3] - 2026-07-01

### Added

- Synced focused app-server schema additions through `rust-v0.142.3`, including workspace message records, external-agent import histories, thread recency metadata, MCP tool-call app context, and plugin dark-logo metadata. [#16](https://github.com/ainame/swift-codex/pull/16)
- Added low-level `CodexRPCClient.accountWorkspaceMessagesRead()` and `CodexRPCClient.externalAgentConfigImportHistoriesRead()` helpers for the newly wrapped app-server RPCs. [#16](https://github.com/ainame/swift-codex/pull/16)

### Changed

- Updated the vendored upstream checkout to `rust-v0.142.3` (`e2b60462a7321517895dd94920661599303a7539`) and refreshed generated v2 models, upstream metadata, and README status notes. [#16](https://github.com/ainame/swift-codex/pull/16)

## [0.141.0] - 2026-06-20

### Added

- Synced focused app-server schema additions through `rust-v0.141.0`, including account token-usage and rate-limit reset-credit records, plugin detail models, thread settings, sleep items, and subagent activity items. [#15](https://github.com/ainame/swift-codex/pull/15)
- Added low-level thread deletion and persisted-goal helpers, with matching `Codex` and `CodexThread` convenience APIs. [#15](https://github.com/ainame/swift-codex/pull/15)
- Added low-level `CodexRPCClient.accountTokenUsageRead()` for the wrapped `account/tokenUsage/read` app-server RPC. [#15](https://github.com/ainame/swift-codex/pull/15)
- Updated the model generator's root set so low-level RPC response models remain reproducible across schema refreshes. [#15](https://github.com/ainame/swift-codex/pull/15)

### Changed

- Updated the vendored upstream checkout to `rust-v0.141.0` (`3fb81667d30d9d24297216ea61fbfcc4351b2aa9`) and refreshed upstream metadata plus README status notes. [#15](https://github.com/ainame/swift-codex/pull/15)
- Constrained `swift-subprocess` to the compatible `0.4.x` line so the independent Examples package does not resolve the incompatible `0.5.0` manifest. [#15](https://github.com/ainame/swift-codex/pull/15)

## [0.137.0] - 2026-06-07

### Added

- Synced focused app-server schema additions from `rust-v0.137.0`, including `Thread.parentThreadId`, paginated turn response models, and account rate-limit spend-control metadata. [#14](https://github.com/ainame/swift-codex/pull/14)
- Added low-level `CodexRPCClient.accountRateLimitsRead()` and `CodexRPCClient.skillsExtraRootsSet(_:)` helpers for the newly wrapped app-server RPCs. [#14](https://github.com/ainame/swift-codex/pull/14)

### Changed

- Updated the vendored upstream checkout to `rust-v0.137.0` (`f221438b691b8f749d98f22077c93ebe01923fbe`) and refreshed upstream metadata plus README version references. [#14](https://github.com/ainame/swift-codex/pull/14)
- Tightened the upstream sync skill so sync runs that produce changes must commit, push, and open a PR before finishing when credentials and network allow it. [#14](https://github.com/ainame/swift-codex/pull/14)

## [0.135.0] - 2026-05-30

### Added

- Synced the app-server schema to `rust-v0.135.0`, adding typed process notifications, image detail fields, plugin share metadata, MCP tool plugin IDs, and remote-control status metadata. [#13](https://github.com/ainame/swift-codex/pull/13)
- Added friendly `Sandbox` presets for thread and turn APIs, matching the upstream Python SDK's `read_only`, `workspace_write`, and `full_access` presets. [#13](https://github.com/ainame/swift-codex/pull/13)

### Changed

- Updated the vendored upstream checkout to `rust-v0.135.0` (`4daceea869704f9f35e0a3949fc34711ef978a4e`). [#13](https://github.com/ainame/swift-codex/pull/13)
- Updated the schema generator and sync workflow to handle the upstream Python package rename from `codex_app_server` to `openai_codex`, and to repair empty submodule checkouts before falling back to external local checkouts. [#13](https://github.com/ainame/swift-codex/pull/13)
- Updated the Swift toolchain pin to `6.3.2`. [#13](https://github.com/ainame/swift-codex/pull/13)

## [0.130.0] - 2026-05-09

Starting with `0.130.0`, `swift-codex` release versions follow the shipped upstream `openai/codex` SDK release number when an upstream sync is released.

### Added

- Added `swift-log` logger injection and structured lifecycle logging across the RPC client, transport, exec, thread, and turn layers. [#5](https://github.com/ainame/swift-codex/pull/5)

### Changed

- Synced the app-server schema to `rust-v0.121.0`, adding typed instruction sources, fork metadata, guardian auto-review payloads, and path-typed `cwd` fields. [#8](https://github.com/ainame/swift-codex/pull/8)
- Synced the app-server schema to `rust-v0.124.0`, adding `ThreadOptions.sessionStartSource`, `ThreadListOptions.sortDirection`, permission-profile payloads, and broader notification-registry coverage. [#10](https://github.com/ainame/swift-codex/pull/10)
- Synced the app-server schema to `rust-v0.130.0`, adding multi-path `thread.list` cwd filters, `useStateDBOnly`, plugin share metadata, thread goal and model-verification notifications, and a `.swift-version` pin for Swift `6.3.1`. [#11](https://github.com/ainame/swift-codex/pull/11)

## [0.0.3] - 2026-03-29

### Added

- Added `CodexRPCClient.pluginList()` / `Codex.plugins()` with typed plugin marketplace models generated from the vendored app-server schema.
- Added `CodexConfig.launchArgsOverride` and `CodexConfig.workingDirectory` to mirror Python app-server launch configuration controls.
- Added regression coverage for plugin-list decoding and transport launch override behavior.

### Changed

- Updated `vendor/openai-codex` to `rust-v0.117.0` (`4c70bff480af37b1bf1a9b352b8341060fe55755`).
- Regenerated app-server v2 models against the updated release schema, including `HookEventName.postToolUse` and plugin marketplace support.
- Moved the `codex-sdk-upstream-sync` skill into this repository and updated it to target Python app-server parity instead of the older TypeScript SDK basis.

## [0.0.2] - 2026-03-29

### Added

- Added a typed JSON-RPC v2 model layer generated into [`Sources/Codex/RPCModels/Generated`](Sources/Codex/RPCModels/Generated).
- Added generated model support for `rawJSON`, `additionalFields`, and union `.unknown(JSONValue)` fallback in [`Sources/Codex/GeneratedModelSupport.swift`](Sources/Codex/GeneratedModelSupport.swift).
- Added `CodexRPCClient` as the low-level JSON-RPC client.
- Added RPC-focused regression tests for typed model round-tripping, unknown union fallback, notification metadata fallback, retry behavior, initialize normalization, approval handling, and thread/turn lifecycle operations.
- Added an updated executable example for startup, approvals, thread list/read, and streamed notifications.

### Changed

- Replaced the old dual-surface SDK with a single JSON-RPC v2 transport based on `codex app-server --listen stdio://`.
- Promoted the RPC-backed API to the primary public surface: `Codex`, `CodexThread`, `CodexTurnHandle`, `CodexConfig`, `ThreadOptions`, `ThreadListOptions`, `TurnOptions`, `RunResult`, `CodexNotification`, and `CodexNotificationPayload`.
- Replaced JSONValue-wrapper protocol models with stored-property generated types such as `Thread`, `Turn`, `ThreadItem`, `ModelListResponse`, `ThreadListResponse`, and `ThreadReadResponse`.
- Aligned response shapes with the vendored schema, including `ThreadListResponse.data`, `ModelListResponse.data`, integer token counts, typed `MessagePhase`, and empty typed interrupt/archive/name/compact responses.
- Switched final-response extraction and notification metadata handling to the typed model layer.
- Updated README, UPSTREAM notes, tests, and examples to document the RPC-only API.
- Split generated RPC v2 models into one file per type under [`Sources/Codex/RPCModels/Generated`](Sources/Codex/RPCModels/Generated) so editors no longer need to open a single 17k+ line file.

### Removed

- Removed the legacy `codex exec` transport and its event/item model family.
- Removed the `AppServerClient`, `AppServerCodex`, `AppServerThread`, `AppServerTurnHandle`, `AppServerNotification`, and `AppServerV2` public surfaces.
- Removed the transitional `AppServerV2ValueModel` / handwritten `JSONValue` accessor layer.

### Upstream Basis

- Swift package version: `0.0.1`
- Vendored upstream checkout: `vendor/openai-codex` at `527244910fb851cea6147334dbc08f8fbce4cb9d`
- Reviewed upstream JSON-RPC basis: `527244910fb851cea6147334dbc08f8fbce4cb9d`
- Notes: the Swift SDK now treats the vendored Python app-server client and v2 protocol schema as the runtime source of truth. The old `exec` transport is no longer part of the public SDK.
