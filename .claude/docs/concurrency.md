# Swift concurrency

## Build settings

| Setting | Value | Effect |
| --- | --- | --- |
| `SWIFT_VERSION` | 6.0 | Data races are compile errors |
| `SWIFT_DEFAULT_ACTOR_ISOLATION` | `MainActor` | Everything is on the main actor unless it says otherwise |
| `SWIFT_APPROACHABLE_CONCURRENCY` | `YES` | A `nonisolated async` function runs on its **caller's** actor |

## The trap

`nonisolated` alone does **not** move async work to the background with these settings. Called from a view model, it still runs on the main thread. Use `@concurrent`:

```swift
nonisolated struct Parser {
    func a(_ data: Data) async throws -> Plan { … }              // ❌ main thread when called from the UI
    @concurrent func b(_ data: Data) async throws -> Plan { … }  // ✅ background
}
```

Measured with this toolchain (Swift 6.4): plain `nonisolated async` called from main ran on the main thread, `@concurrent` did not.

## Which keyword

| Code | Write |
| --- | --- |
| Views, view models, coordinators | Nothing. They are on the main actor by default |
| Models and DTOs | `nonisolated struct X: Sendable`. Without it, `Decodable` belongs to the main actor and cannot be used in the background |
| Pure helpers | `nonisolated func` |
| Networking, JSON decoding, image work | `@concurrent` on the function that does the work |
| Shared mutable state outside the UI (tokens, cache) | `actor` |

## Rules

- Start screen loading with `.task { await model.load() }`. SwiftUI cancels it when the screen goes away.
- For taps, use `Task { await model.save() }` and disable the button while it runs.
- Treat `CancellationError` as normal: no error message.
- Independent requests run in parallel with `async let`.
- Do not use `DispatchQueue`, `Task.detached`, `@unchecked Sendable` or `nonisolated(unsafe)`. If one seems necessary, explain why in a comment.
