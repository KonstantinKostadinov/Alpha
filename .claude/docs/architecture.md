# Architecture: MVVM-C

```
View  ──reads──▶  ViewModel  ──asks──▶  Service ──▶ APIClient   (Service and APIClient come later)
  │                   │
  │                   └── Model (plain nonisolated structs)
  └──"go there"──▶ Coordinator ──▶ tab, navigation path, sheet
```

| Part | Job | Must not |
| --- | --- | --- |
| **Model** | `nonisolated struct`, `Sendable`. Data and rules about that data. | Import SwiftUI |
| **ViewModel** | `@Observable final class`, on the main actor. State of one screen and the actions on it. | Know about other screens, hold a coordinator, import SwiftUI |
| **View** | Draws the view model. Sends taps to the view model (state) or the coordinator (navigation). | Contain business rules |
| **Coordinator** | `@Observable final class`. Owns the selected tab, `NavigationStack` paths and the open sheet, and creates the view models that several of its screens share (advice, calendar, diary, notifications, profile). | Contain business rules |

Small view models live in the same file as their view. A screen with no logic has no view model. Do not add an empty one for symmetry.

## Coordinators

```
AppCoordinator            signed out / player / coach, ad-free flag, "account deleted" alert
├── AuthCoordinator       welcome → email, sport sheet
├── PlayerCoordinator     tabs: Home, Diary, Advice, Coaches, Profile
└── CoachCoordinator      tabs: Calendar, Players, Profile
```

- Each coordinator declares its own `Route` (pushed) and `Sheet` (presented) enums. Adding a screen means adding a case, and the compiler shows where to handle it.
- `AppCoordinator` creates a new child coordinator on sign-in, so nothing from the previous account survives a sign-out.
- Coordinators reach views through the environment: `@Environment(PlayerCoordinator.self)`.
- `NavigationLink(value: Route…)` is allowed for list rows. It writes to the coordinator's path and gives the system chevron for free.

## Folders

```
TennisDiary/
├── App/            entry point, AppCoordinator
├── Models/         Sport, people, sessions, advice
├── SampleData/     the dummy data, the only place it lives
├── DesignSystem/   shared components, date formats
├── Features/
│   ├── Auth/  Player/  Coach/  Profile/
└── Resources/      Assets.xcassets, string catalogs
TennisDiaryTests/   rules and flows, see tech.md
```

## Replacing the dummy data

View models take their data in `init`, with a default from `SampleData`:

```swift
init(items: [AdviceItem] = SampleData.advice)
```

When the API exists, replace that default with a service and an `async func load()`. Introduce a protocol for a service at that point, not earlier, and only when a test or preview needs a second implementation.

## Adding another platform

The target is built from the multiplatform template (`SDKROOT = auto`) with only iOS enabled.

1. Add the platform to `SUPPORTED_PLATFORMS` (for example `macosx`) and set its deployment target.
2. Fix what the compiler reports. UIKit calls are all in `DesignSystem/Platform.swift`. What else will need a variant: `Color(.systemGroupedBackground)` and its siblings, and the keyboard and content types of text fields.
3. Orientation is set per platform in build settings (`UISupportedInterfaceOrientations`), not in code.

Android is a separate native app (Kotlin, Compose) according to the MVP plan. It shares the API contract, not this code.
