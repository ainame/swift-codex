# Upstream Reference

This repository ports the OpenAI Codex SDK work in [`openai/codex`](https://github.com/openai/codex), while the current transport and protocol behavior are reviewed primarily against the vendored Python app-server client and the v2 app-server schema.

## Recorded Upstream Basis

- Upstream repository: `openai/codex`
- Vendored upstream checkout: `vendor/openai-codex`
- Reviewed upstream release: [`rust-v0.179.0`](https://github.com/openai/codex/releases/tag/rust-v0.179.0)
- Vendored upstream commit: `def35dcf1e9d26e96d542cbe87d9db15d088cb6b`
- Reviewed JSON-RPC basis commit SHA: `def35dcf1e9d26e96d542cbe87d9db15d088cb6b`
- Reviewed JSON-RPC basis commit URL: `https://github.com/openai/codex/commit/def35dcf1e9d26e96d542cbe87d9db15d088cb6b`
- Last reviewed date: `2026-12-19`

The vendored submodule commit above identifies which upstream checkout is bundled in this repository. The current Swift runtime transport now follows the vendored Python `openai_codex` client and v2 app-server protocol, not the older `exec` transport.

## Coverage Audit (2026-12-19)

Basis: `rust-v0.179.0` at `def35dcf1e9d26e96d542cbe87d9db15d088cb6b`,
verified against GitHub's latest stable release. The parity target remains focused
raw app-server schema parity. The previous and current release tags diverge from
`ec29bc224d01685e84c0886f2aa2b204bfa5db63`. The previous tag has no unique
changes to the reviewed SDK and protocol paths.

Reviewed Python generated v2 models, the unchanged notification registry and handwritten client, TypeScript item and transport changes, stable and experimental schema exports, and Rust client, server and v2 declarations. The history exports now distinguish stable and experimental list row types.

Generate the full inventory with `python3 Scripts/audit_app_server_surface.py`.
It enumerates 199 client methods and 10 server methods. Source matches identify
review candidates. Carry unresolved gaps forward on each sync.

| Reviewed feature | Status and evidence |
| --- | --- |
| 0.179.0 account sessions | Implemented experimental `accountSession/add` through typed raw and high-level methods, returning the pending browser authorization URL and login ID. Nil switch preference is omitted; explicit values are forwarded. The caller manages browser authorization. Refreshed account switching capability and workspace access metadata. |
| 0.179.0 history and errors | Preserved `[Turn]` and experimental metadata through the renamed exported row type; generated new metadata record variants, optional history `itemsRevision` on list/resume and gateway spend-limit errors. Callers may compare revisions according to the upstream three-read rule; SDK does not cache pages automatically. |
| Focused gap choice (0.179.0) | Account session addition: impact 7/10, effort 3/10, implemented with raw/high-level fixtures. Deferred image and output retrieval: impact 7/10, effort 6/10, requires coordinated experimental item/page reference models and retrieval RPCs. Isolated dynamic-only startup and search/sample stream lifecycle remain deferred. |
| 0.177.3 turn metadata | Implemented optional typed metadata in flat `Turn` entries while retaining `ThreadTurnsListResponse.data: [Turn]`. Exposed experimental `thread/metadata/list` through the RPC client and `CodexThread.listTurnMetadata`. Use the cursor with the same turn scope and continue while a cursor is present, even if a page is empty. |
| 0.177.3 generated models | Regenerated plan types, spend control units, provider-scoped rate-limit params, client turn IDs, dynamic tool metadata, legacy image paths, and partial sample notifications. Existing low-level sampling can send the generated stream flag. A sample stream wrapper and lifecycle coordination remain deferred. |
| Focused gap choice (0.177.3) | Turn metadata paging: impact 8/10, effort 4/10, implemented with a wire fixture. Search streaming cancellation: impact 6/10, effort 7/10, requires separate request-ID and lifecycle work. Environment attachment, unique-directory creation, voice settings, and search MCP selection remain available via raw RPC. |
| 0.174.0 dynamic tool replies | Implemented advertised structured JSON and error replies through the existing typed server-request handlers. Existing content-item replies still work with older servers. The Swift reply model enforces one output key and requires `success: false` for errors, matching Rust deserialization. |
| 0.174.0 generated models | Added image generation metadata, MCP startup duration and prompt wellbeing results. Existing notification and history APIs carry the new fields. |
| Focused gap choice (0.174.0) | Dynamic tool reply compatibility and structured output: impact 8/10, effort 4/10, implemented and covered by wire fixtures. Search streaming cancellation: impact 6/10, effort 7/10, deferred pending request-ID and lifecycle design. Voice settings, guardian review, gateway OAuth, MCP connector filtering, saved side-chat deletion, and the TypeScript indexed web-search option remain outside this sync’s typed convenience APIs. |
| 0.172.0 sync | Implemented `ThreadListOptions.currentAccountOnly` on raw and high-level listing. Nil omits the filter and explicit booleans are forwarded. The server applies it to local history and leaves API-key sessions unfiltered. Refreshed spend-limit errors, model availability metadata, saved realtime inputs, and the optional model override on the existing low-level experimental sample RPC. The generator follows Rust Serde camelCase for realtime content fields and preserves unknown tags as raw JSON. |
| Focused gap choice (0.172.0) | Account-scoped thread listing: impact 7/10, effort 2/10, implemented with wire fixtures. Search streaming cancellation: 6/10, 7/10, deferred pending lifecycle and cancellation fixtures. The matching search filter remains available through raw RPC. Other changes to experimental thread metadata, Bedrock provider selection and permission profile settings remain outside typed convenience APIs. |
| 0.171.0 sync | Implemented `includedThreadIDs` through raw/high-level thread listing; nil is omitted and empty arrays match nothing. Regenerated account update reasons, MCP display metadata, user-verification fields, realtime history/transcripts and typed search partial notifications. Search orchestration/cancellation wrappers remain deferred. |
| Legacy current time handler | Upstream removed `currentTime/read`; Swift retains the public handler and models for older servers. Generator fallback schemas are exact copies from the 0.169.0 experimental export, under `Scripts/LegacySchemas`. |
| Focused gap choice | Inclusion filtering: impact 7/10, effort 2/10; selected and tested on both listing paths. Search streaming cancellation: impact 6/10, effort 7/10; deferred pending request-ID/lifecycle design. Existing runtime lifecycle gaps and broader provider/config wrappers remain deferred as below. |
| Additional list/start gaps | Deferred: `originators`, tri-state `sectionId`, `threadSource` and experimental start controls; require separate public API/serialization fixtures. |
| Image generation results | Implemented typed `fileId` and inline `result` variants through existing item notifications and turn history, preserving input images, generation IDs and unknown fields. File references take precedence when both formats are present. |
| Item lifecycle timestamps | Implemented optional `startedAtMs`/`completedAtMs`, including nested image-result branches; generator propagates shared constraints recursively. |
| Usage, process and hook models | Implemented native usage cost, process output-drain status, new plan/error/hook enum cases, and legacy hook source paths. These models do not add process or hook management convenience APIs. |
| New 0.166.0 request surfaces | Implemented: typed params/results and RPC methods for `thread/sample`, `thread/sample/cancel`, `thread/memory/read`, `account/gcp/setup`, `accountSession/list`, `accountSession/switch`, and `feedback/save`, plus high-level conveniences. Supply a unique sample request ID for explicit cancellation from another task; Swift task cancellation also sends a best-effort cancellation RPC for automatic IDs. Experimental methods require server capability negotiation. |
| New experimental fields | Deferred: fork attachment/prediction MCP controls, attached-thread list filters, ResponsesAPI metadata patching, and realtime voice session IDs. Review delivery is now inline-only upstream; review RPC remains unwrapped. New provider/account/config/plugin/MCP fields outside generator roots remain raw JSON or `additionalFields`. |
| `thread/list.excludedThreadIds` | Implemented through `ThreadListOptions.excludedThreadIDs` on raw and high-level list APIs. Nil is omitted; empty and populated arrays are forwarded unchanged. Server validation enforces the 100-ID bound. |
| `thread/readState/changed` | Implemented typed notification dispatch, thread routing, read/unread position decoding, revision and unknown-field preservation. This does not add a read-state mutation convenience API. |
| New experimental surfaces | Deferred: `thread/readState/update`, `thread/items/read`, fork prediction mode, and environment WebSocket request IDs. Experimental read-state fields on list/read responses remain in `additionalFields`. |
| Outgoing request serialization | Implemented: throwing encoding for typed request params, dynamic tool specs and model-valued thread/turn options. Nonfinite numbers in nested JSON or `additionalFields` throw `EncodingError` before the target RPC is sent; callers can correct the input and reuse the client. Direct `rawJSON` access retains its existing nonthrowing contract and requires JSON-encodable values. |
| Tool output retention and raw history | Deferred: `TurnToolOutput.retain` is outside the existing turn input API; added encryption/status/annotation/logprob fields remain in raw JSON payloads. |
| `thread/start.dynamicTools` | Implemented: function/namespace specs, deferred tool flag, public thread options, start-only serialization; resume/fork reject attempts to replace saved tools. |
| `item/tool/call` | Implemented: generated params/results from standalone upstream exports, typed handler and generic handler dispatch, failure response without a handler, text/image/audio results, arbitrary JSON and unknown-field preservation. |
| Server request IDs | Implemented: string/integer IDs accepted and echoed with their original JSON type; regression tests cover both. Outbound SDK requests still use string IDs. |
| Async server handler scheduling | Implemented: actor-owned concurrent handler tasks leave input processing free for nested RPCs. Close, process termination and `serverRequest/resolved` cancel handlers and suppress late replies. Process generations isolate reopen from stale callbacks; cancellation tokens isolate outgoing waiters. Cancellation is cooperative; applications must make their handlers cancellation-aware. |
| Approval request extensions | Implemented: `CommandExecutionRequestApprovalParams`/`Response` and `FileChangeRequestApprovalParams`/`Response` are generated from the standalone upstream exports and checked against Rust `v2/item.rs`. Optional typed handlers can return every decision, including `acceptForSession`, `cancel`, and the object variants `acceptWithExecpolicyAmendment.execpolicy_amendment` and `applyNetworkPolicyAmendment.network_policy_amendment` (snake_case nested keys as on the wire). The existing `CommandApprovalRequest`/`FileChangeApprovalRequest` wrappers expose the full typed `params` and original `rawParams` to simplified and generic handlers. Invalid params return `-32602` and thrown typed handlers return `-32603`. Params without `startedAtMs` from older servers are accepted only by the simplified and generic paths, with `params == nil`; typed handlers reject them. |
| Independent turn streams | Implemented: per-client actor-isolated demultiplexing keyed by thread and turn ID, with replay of events received after the `turn/start` response (or buffered while it was in flight), one consumer per turn, token-scoped release, and transport failure propagation. The raw `nextNotification()` queue receives an independent copy. Buffers are bounded and report overflow or eviction explicitly. |
| Other server methods | Implemented dedicated typed handlers for auth refresh, attestation, client time, permission requests, user input and MCP elicitation. Generic handlers retain precedence. Missing handlers return `-32601`, malformed parameters `-32602`, and thrown handler failures `-32603` without exception details. MCP schemas/content/metadata remain generic JSON; unsupported or malformed modes are never reinterpreted as a different consent flow. |
| Legacy server approvals | Intentionally unsupported by specialized handlers: `applyPatchApproval` and `execCommandApproval` belong to legacy turn APIs; use the generic handler if required. |
| Other client request surfaces | Deferred: broader account/auth/configuration, environment, plugin sharing, permission profiles, process/fs, realtime, thread-history/settings, MCP read/call and other unwrapped methods remain raw-RPC-only. Run the inventory for the full method/field list; do not infer convenience support from generated models. |
| Other experimental request fields | Deferred: fields such as thread runtime workspace roots, permission profiles, history mode, environments, selected capability roots, and daybreak options remain outside the existing Swift convenience APIs. |
| Stable thread history paging | Implemented typed `thread/turns/list` and `thread/items/list` on the RPC client and `CodexThread`. Pass continuation and reverse-direction cursors as returned by the server. Item anchors are exclusive and require a visible turn ID. Callers control paging. Experimental item-output deferral and full-item reads remain outside the high-level API. |
| Python SDK orchestration | Deferred: prior notification coalescing, cancellation recovery, thread start locking, logical goal operations and automatic history traversal remain deferred. |

### Release sync and gap selection (2026-11-21)

Reviewed the Python SDK, including generated `v2_all.py`, notification registry,
and provider RPC fixtures, plus the combined stable v2 schema, standalone
client/server exports and the Rust common, thread, item, turn and provider wire
declarations. The handwritten Python client and notification registry were
unchanged. The prior and current release tags diverge from
`cb1bc0ae4ed996c67a6e118bf79a7435f0d3f0d2`. The prior tag's unique commits
change CLI release, execution-policy and Windows sandbox files. The Python SDK
and app-server protocol files have no prior-tag-only changes.

| Candidate | Impact / effort | Outcome |
| --- | --- | --- |
| History pagination and item anchors | 8 / 5 | Implemented stable turn and item pages with server-owned cursor and anchor semantics. Experimental deferred-output recovery and automatic iteration remain deferred. |
| Cancellation recovery and thread-start coordination | 8 / 8 | Deferred pending coordinated cancellation and orphaned-start lifecycle fixtures. |
| Provider configuration and account security | 6 / 6 | Deferred: provider updates need explicit-null patch and authentication contract tests. The new `modelProvider/list`, `modelProvider/config/write`, `account/securitySetup/read`, and experimental `thread/prepareApprovedPlan` methods are accessible via raw RPC. |

Refreshed the existing generated roots for assistant-message moderation metadata,
completion content-token counts, function-output audio references, gateway OAuth
login IDs, inference-hook errors and sampling during an in-progress turn.
The generated function-output audio type now uses enum branches. Sample
`allowInProgressTurn` is available in the existing low-level experimental API.
Provider selection in `model/list`, current-account search filters, and new
experimental settings and output-deferral fields remain outside the Swift
convenience APIs. For experimental item paging fields use the raw wire escape
hatches and negotiate the server capability.

109 SDK tests and the independent Examples build passed with Xcode 27.2.
Claude Code reviewed the Swift history API and fixture patterns. Upstream wire
semantics were checked against the release commit independently.
Live app-server integration remains unverified.

### Release sync and gap selection (2026-11-07)

Reviewed the Python generated models/notification registry and unchanged handwritten
client, combined stable schema, standalone experimental exports, Rust common wire
declarations and thread/turn/item declarations. The refreshed inventory adds
`thread/guardianReview` (experimental); this remains raw-RPC-only because its
persistent thread subscription needs a dedicated lifecycle/API slice.

| Candidate | Impact / effort | Outcome |
| --- | --- | --- |
| Human approval checkpoints | 9 / 3 | Selected: explicit `CodexConfig.requiredHumanApproval` opt-in, rejected without experimental API, and typed handler decisions restricted to accept/decline/cancel. Simplified callbacks already return one-time decisions. The generic handler remains application-owned and unfiltered. No automatic claim that a human reviews requests. |
| History pagination and item anchors | 8 / 5 | Deferred: opaque cursors, exclusive anchors and high-level paging need a dedicated lifecycle slice. |
| Cancellation recovery and thread-start coordination | 8 / 8 | Deferred: cross-request coordination and orphaned-start cleanup require lifecycle fixtures; unchanged Python handwritten code does not close this gap. |

Regenerated audio URL/file-ID inputs and section-change notifications; section
removal explicitly retains its required `sectionId: null` when encoded. Sampling
params now expose `interruptOnCancel`; its policy remains caller-selected. Audio
input changes from a struct to a union, and approval/notification enums gain cases.
Broader Python orchestration, tool-output retention and experimental fields remain
as recorded above. This sync preserves focused raw schema parity.

Validation for the 0.167.0 sync: 107 SDK tests and independent Examples build
passed using Xcode 27.2 / Swift 6.4.2; 833 generated files were deterministic and
diff checks passed. Claude Code implemented the bounded approval slice; its own
gates were blocked by sandbox network/toolchain restrictions. The orchestrator
reviewed the entire diff, migrated the audio fixture and ran the gates independently.
No live provider/model integration ran.

### Follow-up gap selection (2026-11-01)

Scores are user impact / implementation effort, each from 1 to 10:

| Candidate | Score | Decision and evidence |
| --- | --- | --- |
| Recoverable outgoing serialization | 9 / 3 | Selected. Client builders called generated `rawJSON`, reaching `losslessEncodeJSONValue` and `fatalError` for caller-supplied NaN/infinity. Existing generated `encode(to:)` and raw transport encoding already throw; use that path consistently. |
| History pagination and item anchors | 8 / 5 | Deferred. Rust `v2/thread.rs` defines turn/item pages, opaque continuation/backwards cursors and exclusive item anchors requiring a visible turn. Add typed endpoints and high-level paging in a dedicated slice. |
| Cancellation recovery and thread-start coordination | 8 / 8 | Deferred. Python `async_client.py` cleans up unclaimed starts, while `client.py` serializes starts per thread. Swift actor reentrancy requires explicit coordination and lifecycle fixtures; outgoing waiter cancellation alone does not close this gap. |
| Read-state mutation and bounded item reads | 6 / 4 | Deferred. Rust `common.rs` marks both methods experimental; negotiate capability and validate the actual mutation/read behavior in a dedicated slice. |
| Tool-output retention | 5 / 5 | Deferred. Rust `v2/turn.rs` includes `TurnToolOutput.retain`; Swift needs a usable tool-output input API and lifecycle coverage first. |

This closes a Swift request failure-path gap against the same raw app-server
schema basis; it does not establish Python orchestration parity. Python's
`client.py::_write_message` uses `json.dumps` (which permits nonstandard nonfinite
tokens by default); Swift deliberately rejects those values as invalid JSON.
The generated `rawJSON` convenience itself remains unchanged. Existing
notification coalescing, logical goals and broader unwrapped RPC gaps remain
deferred as listed above.

Follow-up validation: 101 SDK tests, the independent Examples build, deterministic
model regeneration and diff checks passed with Xcode 27.2 / Swift 6.4.2. Claude
Code implemented the request-path changes and initial tests, reaching its turn
cap before validation; the orchestrator reviewed the diff, corrected the test
fixture and independently ran the gates. Live provider/model integration was
not exercised.

Reviewed source files include `app-server-protocol/src/protocol/{common.rs,v2/thread.rs,v2/item.rs}`,
`schema/json/{ServerRequest,DynamicToolCallParams,DynamicToolCallResponse}.json`,
`protocol/src/dynamic_tools.rs`, and `app-server/src/{dynamic_tools,outgoing_message}.rs`.
Stable `ThreadStartParams` omits `dynamicTools`, and the combined v2 schema omits
server-call params/results, so stable-only schema regeneration cannot port this flow.
Verification: local SDK tests cover registration, typed dispatch, original request IDs,
responses and item lifecycle. The upstream `0.162.1` app-server accepted function and
namespace registration with `experimentalApi: true` in an isolated ephemeral thread.
That registration smoke test used direct JSON-RPC; live model-driven invocation and
application UI rendering have not been verified.

## How To Keep This In Sync

When porting new behavior from upstream or validating parity:

1. Identify the exact `openai/codex` commit used as the basis.
2. Review the relevant files from the vendored checkout in `vendor/openai-codex`.
3. Update this file with:
   - the exact commit SHA
   - a GitHub commit URL
   - the review date
   - the specific upstream files or features reviewed
   - any intentional Swift-specific deviations
4. Update [`README.md`](README.md) if the public status or supported behavior changed.
5. Update [`CHANGELOG.md`](CHANGELOG.md) with user-visible changes.
6. Update [`NOTICE`](NOTICE) only if attribution requirements change or additional derived material is imported.

## Sync Notes

### 0.166.0

- Outgoing serialization safety (same basis `6ff1e1ca3b30fc8b914720681fcf5fe62e95f856`, reviewed 2026-11-01): reviewed Swift request builders, generated Codable support and transport send-failure cleanup against Python `client.py` and Rust `v2/{thread,turn}.rs`/`common.rs`. Invalid nonfinite request values now follow throwing encoding instead of trapping through `rawJSON`; valid unknown fields and optional omission semantics are retained. No vendor, generator, version or attribution changes are required.

- Vendored checkout: `vendor/openai-codex` at `6ff1e1ca3b30fc8b914720681fcf5fe62e95f856` (`rust-v0.166.0`, published 2026-10-29), verified live on 2026-10-31. The stable release branch diverges from the prior pin at `703d253ed676c26e4b9708a374b7344b5c1bcc53`; this is an intentional release-to-release update rather than a fast-forward.
- Reviewed `sdk/typescript`, Python handwritten client, generated `v2_all.py` and notification registry, SDK tests/examples, combined and standalone JSON exports (including `ClientRequest`/`ServerRequest`), and Rust `common.rs` and `v2/{item,thread,turn,review,account,config,hook,process,thread_usage}.rs`. TypeScript, handwritten Python client, notification registry, and server request exports are unchanged.
- Parity target: focused raw app-server schema parity. Regenerated model roots, fixed nested shared-constraint propagation and untagged union fallback selection, and wrapped the seven new request methods listed in the coverage audit. The complete inventory is 182 client and 11 server methods; six new dedicated server handlers and independent scheduling are implemented, while other deferred gaps remain in the coverage audit above.
- Breaking generated API changes: `ImageGenerationThreadItem` (and its second generated form) is now an enum with file-ID and inline-result branches. Construct `ResultThreadItem` and wrap it in `.result(...)` for inline results; match `.fileId(...)` for file references. `HookRunSummary.sourcePath` now uses `LegacyAppPathString` instead of `AbsolutePathBuf`.
- Intentional Swift deviations: async/await APIs and focused generated root scope are retained. Experimental model roots come from the vendored precomputed export (Python 3.14 or the `zstd` CLI is required to regenerate). `AccountSessionsSwitchResponse` browser-login keys follow Rust `serde(rename_all_fields = "camelCase")` (`authUrl`/`loginId`), correcting snake-case keys in the schema export. MCP requested schemas, content and metadata remain generic JSON. Optional null fields encode as omitted. No new attribution requirements were identified. Local fixtures validate typed requests, handler scheduling/cancellation/reopen, server errors/capabilities and model/notification/history paths; live model-driven image generation is not verified.
- Approvals and turn streams (same basis `6ff1e1ca3b30fc8b914720681fcf5fe62e95f856`, reviewed 2026-11-01): reviewed the standalone `CommandExecutionRequestApprovalParams`, `CommandExecutionRequestApprovalResponse`, `FileChangeRequestApprovalParams` and `FileChangeRequestApprovalResponse` exports, and `app-server-protocol/src/protocol/v2/item.rs` (`CommandExecutionApprovalDecision`, `CommandExecutionApprovalKind` with `serde(default)`, `CommandExecutionRequestApprovalParams`). Intentional Swift deviations: `kind` stays optional in Swift; `nil` means the upstream default `command`. The simplified handlers keep `approve`/`deny` (sent as `accept`/`decline`) and their default `approve`. The legacy `startedAtMs` compatibility path validates the remaining params but never invents a timestamp. Turn routing is client-side: thread-only notifications fan out to that thread's open turns and unscoped notifications stay raw-only. Completed-but-unclaimed replay is bounded; live streams and raw readers have independent delivery. Swift intentionally permits one active consumer per turn, whereas Python supports multiple cursors. Invalid typed handler payloads use throwing wire encoding. These paths are fixture-verified only.

### 0.163.0

- Vendored checkout: `vendor/openai-codex` at `83086188ae0614bd882818ff1aa23f3194962012` (`rust-v0.163.0`, published 2026-10-15), verified live on 2026-10-17. The stable release branch diverges from the prior pin at `ac9b5b8380517ded445b09dd3196d8d9e2ba3c59`.
- Reviewed `sdk/typescript`, Python handwritten runtime, examples/tests, generated `v2_all.py` and notification registry, combined and standalone JSON schemas, and Rust `common.rs`, `v2/thread.rs`, `v2/turn.rs`, and `v2/environment.rs`. TypeScript and handwritten Python runtime behavior are unchanged.
- Parity target: focused raw app-server schema parity, adding thread-list exclusions and typed read-state notifications. Generated model presence is not full SDK or experimental RPC parity.
- Read-state notification models cover read, thread-start unread, and turn unread positions. Stable combined schemas omit experimental `readStates`/`readState` response fields; those remain accessible through existing `additionalFields`.
- New experimental read-state mutation/item-read requests, prediction-mode forks, environment WebSocket IDs, and tool-output retention are deferred. Existing deferred gaps in the audit above remain unchanged.
- Intentional Swift deviations: async/await APIs and generated root scope are retained. Optional null fields encode as omitted, following existing ObjectModel behavior. No new attribution requirements were identified.

### 0.162.1

- Vendored checkout: `vendor/openai-codex` at `092d3acd6bec3e3a14bdc7e7a2810ab628ab759d` (`rust-v0.162.1`), verified as the latest stable GitHub release on 2026-10-10 the release branch diverges from the previous pin at `c248f6d48b97eb4a2aa56147a0b11b7d763278b9`. The reviewed delta retains prior generated features apart from the documented skill path wrapper change.
- Reviewed upstream files:
  - `sdk/typescript/src/{exec,thread,turnOptions,index}.ts` and `sdk/typescript/tests/run.test.ts`
  - `sdk/python/src/openai_codex/generated/v2_all.py` and `generated/notification_registry.py`
  - `sdk/python/src/openai_codex` handwritten runtime files (unchanged from the prior basis)
  - `codex-rs/app-server-protocol/schema/json/codex_app_server_protocol.v2.schemas.json`
- Parity target: focused raw app-server schema parity for generated models and existing RPC APIs; TypeScript's per-turn cyber selection is exposed through the app-server transport.
- Generated additions: thread prediction notifications/results, partial-answer phases, turn root IDs, subagent model/reasoning metadata, MCP OAuth login IDs, misalignment review targets, and goal mutation origins.
- Existing turn APIs now accept per-turn cyber selection and parent/root turn IDs. Existing goal set/clear APIs forward optional explicit provenance; omitted provenance does not supply user authorization.
- Skill paths changed from `AbsolutePathBuf` to `LegacyAppPathString`, matching upstream's legacy path support. Callers constructing typed skill paths may need to update their wrapper type.
- The schema's new unconstrained error branch uses Swift's existing `.unknown(JSONValue)` fallback, preserving round trips and known-case decoding.
- Remaining schema-only gaps: attachment-owner lookup, environment skill requirements, browser extension headers, independent speed-mode requirements, additional-tools raw response items, and broader request surfaces are not exposed by new convenience APIs. Previously recorded Python orchestration, item-history cursor/anchor, and MCP server-name filtering gaps remain.
- Intentional Swift-specific deviations: Swift API conventions and async/await remain unchanged; cyber selections use app-server camel-case wire values rather than exec CLI snake-case flags. Model generation remains limited to the roots in `Scripts/generate_app_server_v2.py` and notification registry.

### 0.160.0

- Vendored checkout: `vendor/openai-codex` at `a956835d020762cb2b570053af06f643a11c0ecc` (`rust-v0.160.0`)
- Reviewed upstream files:
  - `sdk/python/src/openai_codex/generated/v2_all.py`
  - `codex-rs/app-server-protocol/schema/json/codex_app_server_protocol.v2.schemas.json`
  - `sdk/python/src/openai_codex/api.py` and `sdk/python/src/openai_codex/generated/notification_registry.py` (unchanged from the prior basis)
  - `sdk/typescript` (unchanged from the prior basis)
- Parity target: focused raw app-server schema parity for the generated Swift model roots.
- Generated additions: `flexUnavailable` and `tooManyDenials` error cases, and the `promax` plan type.
- The stable release was cut from a branch that diverged before the prior vendored commit. Its schema removes plugin extension definitions and the typed `PluginSummary.extensions` field. Unknown plugin fields continue to round-trip through `additionalFields`; callers using the removed generated types or property must migrate.
- Remaining schema-only gaps: `ListMcpServerStatusParams.serverName` and the item-history cursor/anchor additions have no Swift convenience API. The previously recorded Python SDK and broader request-surface gaps also remain.
- Intentional Swift-specific deviations: Swift API conventions and async/await remain unchanged; the generated model scope stays limited to the roots in `Scripts/generate_app_server_v2.py`.

### 0.157.1

- Vendored checkout: `vendor/openai-codex` at `36650394c5b38c2990ccf2a3457165ca3e9d9726` (`rust-v0.157.1`)
- Reviewed upstream files:
  - `sdk/python/src/openai_codex/api.py`
  - `sdk/python/src/openai_codex/_inputs.py`
  - `sdk/python/src/openai_codex/_message_router.py`
  - `sdk/python/src/openai_codex/generated/notification_registry.py`
  - `codex-rs/app-server-protocol/schema/json/codex_app_server_protocol.v2.schemas.json`
  - `sdk/python/src/openai_codex/generated/v2_all.py`
- Reviewed generator behavior:
  - `Scripts/generate_app_server_v2.py` regenerates Swift v2 models from the vendored schema
- Reviewed upstream features:
  - file-ID image sources for user input and tool output, with shared discriminator/detail fields and existing realtime session IDs preserved by the generator
  - gateway OAuth status notifications, model access programs, plugin extensions, and MCP app UI metadata
  - disabled plugin IDs on thread lifecycle responses/settings and collaboration mode on resume responses
  - reviewed Python API documentation changes; TypeScript SDK has no changes since the previous basis
  - added typed low-level `thread/attachment/add`, `thread/attachment/list`, and `thread/attachment/remove` requests plus attachment lifecycle notifications
  - refreshed generated registry coverage for project, queue, revert, realtime, MCP event-stream, strict-review, and auth-recovery notifications
  - reviewed Python SDK external-message inputs, resumed-thread turn-history selection, per-turn options, and independently subscribable turn streams
- Parity target:
  - focused raw app-server schema parity for the Swift model and low-level RPC surfaces used by this package
- Remaining upstream gaps not ported end to end:
  - gateway OAuth request helpers, MCP resource-read parameters, and broader account/configuration request additions remain outside the focused generated roots and convenience API
  - the Python SDK's logical goal-operation orchestration, notification coalescing, cancellation recovery, and per-thread start locking are not yet ported; this sync exposes the underlying persisted-goal RPCs only
  - Python's external-message input, resumed-thread turn-history selection, per-turn options, and independently subscribable turn streams remain unported from the high-level Swift API
  - pagination, revert, plugin-reconcile, realtime, and MCP event-stream request endpoints remain schema-only because the current Swift convenience API does not expose them end to end
- Intentional Swift-specific deviations:
  - the repository still follows Swift API conventions and async/await rather than upstream TypeScript or Python wrappers
  - persisted goals are exposed as direct actor methods rather than the Python SDK's synchronous and asynchronous logical-turn stream wrappers

### 0.137.0

- Vendored checkout: `vendor/openai-codex` at `f221438b691b8f749d98f22077c93ebe01923fbe` (`rust-v0.137.0`)
- Reviewed upstream files:
  - `codex-rs/app-server-protocol/schema/typescript/ClientRequest.ts`
  - `codex-rs/app-server-protocol/schema/typescript/v2/Thread.ts`
  - `codex-rs/app-server-protocol/schema/typescript/v2/ThreadResumeInitialTurnsPageParams.ts`
  - `codex-rs/app-server-protocol/schema/typescript/v2/TurnsPage.ts`
  - `codex-rs/app-server-protocol/schema/typescript/v2/RateLimitSnapshot.ts`
  - `codex-rs/app-server-protocol/schema/typescript/v2/SpendControlLimitSnapshot.ts`
  - `codex-rs/app-server-protocol/schema/typescript/v2/GetAccountRateLimitsResponse.ts`
  - `codex-rs/app-server-protocol/schema/typescript/v2/SkillsExtraRootsSetParams.ts`
  - `codex-rs/app-server-protocol/schema/typescript/v2/SkillsExtraRootsSetResponse.ts`
- Reviewed upstream features:
  - `Thread.parentThreadId` for subagent parent linkage
  - `skills/extraRoots/set` request support
  - paginated turn response records for thread history
  - account rate-limit multi-bucket and spend-control metadata
- Parity target:
  - focused raw app-server schema parity for the Swift model and low-level RPC surfaces used by this package
- Remaining upstream gaps not ported end to end:
  - the full `rust-v0.137.0` schema includes broader config, MCP server status, remote-control, plugin, thread-history, and app-server transport changes that are still not wrapped as Swift convenience APIs
- Intentional Swift-specific deviations:
  - the repository still follows Swift API conventions and async/await rather than upstream TypeScript or Python wrappers
  - generated-style model files were refreshed manually for this constrained automation run because the local submodule could not fetch GitHub objects in the sandbox

### 0.135.0

- Vendored checkout: `vendor/openai-codex` at `4daceea869704f9f35e0a3949fc34711ef978a4e` (`rust-v0.135.0`)
- Reviewed upstream files:
  - `sdk/python/src/openai_codex/api.py`
  - `sdk/python/src/openai_codex/async_client.py`
  - `sdk/python/src/openai_codex/client.py`
  - `sdk/python/src/openai_codex/errors.py`
  - `sdk/python/src/openai_codex/_sandbox.py`
  - `sdk/python/src/openai_codex/generated/v2_all.py`
  - `sdk/python/src/openai_codex/generated/notification_registry.py`
  - `codex-rs/app-server-protocol/schema/json/codex_app_server_protocol.v2.schemas.json`
- Reviewed upstream features:
  - Python SDK package rename to `openai_codex`
  - Python SDK `Sandbox` presets for thread lifecycle sandbox modes and turn sandbox policies
  - notification registry entries for `process/exited` and `process/outputDelta`
  - image input detail fields, MCP tool-call plugin IDs, expanded remote-control status payloads, and refreshed plugin share metadata
  - schema additions for permission profiles, plugin installed/share checkout, thread goal requests, additional context, and related app-server configuration records
- Parity target:
  - Python SDK parity for the friendly sandbox preset surface, while continuing to regenerate Swift protocol models directly from the vendored v2 schema and upstream notification registry
- Remaining upstream gaps not ported end to end:
  - the schema and Python SDK now include additional request surfaces such as account login, `hooks/list`, `permissionProfile/list`, `plugin/installed`, `plugin/share/*`, `process/*`, thread goal APIs, `thread/turns/list`, `mcpServer/resource/read`, and `mcpServer/tool/call`, but this repository still only exposes the previously implemented RPC convenience methods plus sandbox presets
- Intentional Swift-specific deviations:
  - the repository still follows Swift API conventions and async/await rather than Python synchronous wrappers
  - `JSONValue.number(Double)` remains the raw escape hatch type, while generated typed models use integer fields where the schema requires them
  - the public Swift `ServiceTier` wrapper remains as a compatibility enum even though the current upstream schema models those request fields as unconstrained strings
  - the SDK keeps explicit `Codex`, `CodexThread`, and `CodexTurnHandle` handle types separate from protocol record types like `Thread` and `Turn`
  - the Swift package still exists as a porting project derived from the broader `openai/codex` SDK work, but runtime semantics now come from the JSON-RPC app-server basis above

Compatibility note for 0.167.0: generated `CommandExecutionApprovalKind` now uses
`.unknown(JSONValue)` in place of `.unrecognized(String)` and `rawJSON` in place
of `rawValue`, reflecting the upstream union schema.
