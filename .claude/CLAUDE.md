# Tennis Diary (Тенис дневник)

iPhone app for tennis and padel coaches and their players. SwiftUI, iOS 26.0+, iPhone, portrait only.
Current stage: **design only, with dummy data**. No networking, storage or real sign-in yet. Changes last until the app closes.

Mock inputs: password `tenis2026` deletes the account, reset code `000000` is the wrong one, any other 6 characters work.

## Read before you change something

| Topic | File |
| --- | --- |
| What to do next | `.claude/tasks.md` |
| Layers, coordinators, folders | `.claude/docs/architecture.md` |
| Colours, type, components, Liquid Glass | `.claude/docs/design-system.md` |
| Stack, versions, build settings, tests, known quirks | `.claude/docs/tech.md` |
| API client on URLSession (not built yet) | `.claude/docs/networking.md` |
| Actors, `nonisolated`, `@concurrent` | `.claude/docs/concurrency.md` |
| Flows designed here, not in the design file | `.claude/docs/flows.md` |
| Bulgarian and English | `.claude/docs/localization.md` |
| Product scope | `tennis-diary-mvp-plan.md`, then `spec-profile-settings-sports.md` (newer, wins on conflicts) |

Design source: https://claude.ai/artifact/1i6k8Sm4XENUuUpzMrLL3o

## Rules

- MVVM-C. Views never decide where to go next: they call a coordinator.
- System components first. Custom UI only for what is listed in the design system.
- Liquid Glass only in bars, tab bar and sheets. Never on cards, rows or content buttons.
- No third-party packages without asking.
- Every type that crosses an actor boundary is `nonisolated` and `Sendable`.
- UI text is written in Bulgarian in code and is the key in `Localizable.xcstrings`. Every new text needs English there; a test checks it.
- Deployment target is iOS 26.0: anything newer needs `if #available`.

## Commands

```sh
# Build
xcodebuild -project TennisDiary.xcodeproj -scheme TennisDiary -destination 'generic/platform=iOS Simulator' build
# Test
xcodebuild -project TennisDiary.xcodeproj -scheme TennisDiary -destination 'platform=iOS Simulator,name=iPhone 17' test
```

New files inside `TennisDiary/` and `TennisDiaryTests/` join their target automatically (synchronized folders), so the project file needs no edits.
