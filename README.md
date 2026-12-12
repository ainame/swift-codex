# swift-codex

Use the OpenAI Codex CLI from Swift. Start a conversation about a repository, ask follow-up questions, and stream the response into your own app or command-line tool.

The SDK launches a local `codex app-server` process and communicates over stdio. Use `Codex` for threads and turns, or `CodexRPCClient` for direct access to typed JSON-RPC v2 requests and notifications.

## Installation

You’ll need Swift 6.2 or later and the Codex CLI. On macOS (13 or later), you can install the CLI with Homebrew and sign in:

```sh
brew install --cask codex
codex login
```

The SDK looks for `codex` on your `PATH`. To use a specific binary, set `CodexConfig.codexPathOverride`.

In `Package.swift`, add the package to `dependencies`:

```swift
.package(url: "https://github.com/ainame/swift-codex.git", from: "0.174.0")
```

Then add the library to your target’s dependencies:

```swift
.product(name: "Codex", package: "swift-codex")
```

## Run a conversation

A thread keeps the conversation history. Each call to `run` sends one prompt and waits for the turn to finish. Run this from a repository you want to explore:

```swift
import Codex

let codex = try await Codex()
let thread = try await codex.startThread(options: .init(sandboxPreset: .readOnly))

let overview = try await thread.run("What does this repository do?")
print(overview.finalResponse ?? "")

let followUp = try await thread.run("Which file should I read first?")
print(followUp.finalResponse ?? "")

await codex.close()
```

To continue in a later session, save `thread.id` and pass it to `codex.resumeThread(id:)`. To explore a different approach from the same history, use `codex.forkThread(id:)`.

## Stream a response

To display text as it arrives, use `turn` on an open thread and consume its notification stream:

```swift
let turn = try await thread.turn("Walk me through the main entry point.")
let notifications = try await turn.stream()

for try await notification in notifications {
    if case .agentMessageDelta(let message) = notification.payload {
        print(message.delta, terminator: "")
    }
}
print()
```

The stream ends when the turn completes. You can also handle events such as `.itemCompleted` to show tool activity. Each turn supports one active stream.

## Read saved turn metadata

On servers that support experimental metadata, call `thread.listTurns(itemsView: .summary)` to read the first metadata page on each stored turn. If `turn.metadata?.nextCursor` is present, pass it to `thread.listTurnMetadata(turnID: turn.id, cursor: cursor)`. Keep the same turn ID on subsequent pages.

## Configuration

- Set the working directory, model, and sandbox in `ThreadOptions`. Use `.workspaceWrite` when a task needs to edit files.
- Pass an array of `InputItem` values to `run` or `turn` to combine text with images, skills, or mentions. Set `TurnOptions.outputSchema` when you need a structured response.
- Supply command and file-change approval handlers in `CodexConfig` if your application needs to ask the user before granting a request. The default handlers approve both kinds of request.
- Register application-defined tools with `ThreadOptions.dynamicTools` and handle calls with `CodexConfig.dynamicToolCallHandler`. This API is experimental. When a request advertises `supportedResultFormat: .structuredContent`, the handler can return structured JSON or an error message.

## Examples and development

The [runnable example](Examples/Sources/BasicExample/main.swift) uses `CodexRPCClient` to list threads, read a conversation, and stream turn progress. From a checkout, run it with:

```sh
swift run --package-path Examples basic-example
```

Run `swift test` to test the SDK. The suite uses a stub CLI, so tests can run without signing in.

## Compatibility and license

The API is under active development and may change between releases. The published Swift package 0.174.0 tracks upstream Codex 0.174.0. This checkout tracks upstream Codex 0.177.3. See the [changelog](CHANGELOG.md) for migration notes and the [upstream reference](UPSTREAM.md) for protocol coverage. Windows is currently unsupported.

This project is a Swift port of the SDK work in [openai/codex](https://github.com/openai/codex), distributed under the [Apache License 2.0](LICENSE). See [NOTICE](NOTICE) for attribution.
