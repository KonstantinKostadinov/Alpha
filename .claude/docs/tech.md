# Tech

What the app is built with and why. Layers are in `architecture.md`, colours and components in `design-system.md`.

## Stack

| Area | Choice | Why |
| --- | --- | --- |
| UI | SwiftUI | System components and Liquid Glass come for free |
| State | Observation (`@Observable`) | A view redraws only for what it reads |
| Navigation | `NavigationStack` and `TabView`, driven by coordinators | See `architecture.md` |
| Language | Swift 6 mode | Data races are compile errors |
| Photos | PhotosUI to pick, ImageIO to downsize | No photo permission needed |
| Texts | String Catalogs, Bulgarian and English | See `localization.md` |
| Tests | Swift Testing | |
| Packages | None | Ask before adding one |

**Agreed, not built yet:** URLSession for the API (`networking.md`), Keychain for tokens, StoreKit 2 for subscriptions.

**Proposed in the MVP plan, can still change:** a Node.js API with MongoDB, and a separate Android app in Kotlin with Jetpack Compose.

## Versions

| | |
| --- | --- |
| Xcode | 27.2 |
| Deployment target | iOS 26.0. Anything newer needs `if #available` |
| Devices | iPhone, portrait |
| Bundle identifier | `com.example.TennisDiary`, a placeholder |

## Build settings that matter

| Setting | Value | Effect |
| --- | --- | --- |
| `SDKROOT` | `auto` | Multiplatform target with only iOS enabled |
| `SWIFT_DEFAULT_ACTOR_ISOLATION` | `MainActor` | Background work has to ask for it, see `concurrency.md` |
| `SWIFT_APPROACHABLE_CONCURRENCY` | `YES` | `nonisolated async` runs on its caller's actor |
| Development region | `bg` | Must match the language of the texts in code. Do not change it, see `localization.md` |

- The project uses **synchronized folders**: a new file in `TennisDiary/` or `TennisDiaryTests/` joins its target by itself.
- `TennisDiary-Info.plist` holds only what has no build setting. The rest of the Info.plist is generated.

## Tests

- `RulesTests.swift`: rules of the models and forms. `FlowTests.swift`: reviews, blocks, password reset, notifications, photos, diary, translations.
- Tests check view models and models, not views. Pass data in `init` instead of using mocks.
- The scheme runs tests in Bulgarian, so expected texts are Bulgarian.
- There are no UI tests in the project. A UI test that should run in English has to set `-AppleLanguages` itself, because of the line above.

## Good to know

- **Building in Xcode rewrites the string catalogs.** Commit those changes together with the code that caused them.
- **"Use Strong Password?"** slides up over the first password field in sign-up. While it is open, typed characters replace each other. This is iOS, not the app: a bare `SecureField` does the same.
- **Screenshots of password fields** are empty and hide the keyboard, also because of iOS.
- **Taps do nothing in the simulator?** Device Hub can pass the Mac's trackpad on as a real one, with tap-to-click off. Press until it clicks, or turn off "Simulate Trackpad or Mouse".
