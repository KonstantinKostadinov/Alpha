# Tennis Diary

A shared training diary for tennis and padel. Coaches plan sessions and give advice, players follow it and log how it went, and both see the progress in one place.

iPhone app in SwiftUI, in Bulgarian and English.

> **Status: design only.** Every screen works, but with dummy data. There is no server, storage or real sign-in yet, and changes are lost when the app closes.

| Home | Diary | Calendar | Player progress |
| :---: | :---: | :---: | :---: |
| ![Player's home with the next session](docs/screenshots/home.png) | ![Player's diary with sessions by month](docs/screenshots/diary.png) | ![Coach's calendar for a day](docs/screenshots/calendar.png) | ![A player's progress, as the coach sees it](docs/screenshots/player-progress.png) |
| Player | Player | Coach | Coach |

## What it does

**Players**
- See the next session and its plan
- Tick off advice before the next practice
- Log sessions with a coach and solo practice, with a rating
- Look back through a diary with numbers for the last 30 days
- Find coaches by name, city or club, or join one with a code

**Coaches**
- Plan sessions in a week or month calendar, next to their own blocks
- Write a note and advice after each session
- Accept requests and invite players with a code
- Follow each player's progress across all their coaches

## Run it

You need Xcode 27.2 and an iPhone simulator with iOS 26 or later.

1. Open `TennisDiary.xcodeproj`.
2. Choose an iPhone simulator and press **⌘R**.

To run it on a real iPhone, set your own team and bundle identifier first. It is `com.example.TennisDiary` for now.

### Getting past the sign-in

Choose **Player** or **Coach**, then:

| Way in | What to do |
| --- | --- |
| Apple or Google | Choose a sport and continue. No real account is used |
| Email sign-in | Any valid-looking email and any password |
| Password reset | Any 6-character code works, except `000000`, which shows the error |
| Delete account (in Profile) | The password is `tenis2026` |

If light taps do nothing in the simulator, press the trackpad until it clicks, or turn off **Simulate Trackpad or Mouse** in Device Hub.

### Tests

Press **⌘U** in Xcode, or:

```sh
xcodebuild -project TennisDiary.xcodeproj -scheme TennisDiary \
  -destination 'platform=iOS Simulator,name=iPhone 17' test
```

Use the name of any simulator you have installed. One of the tests fails if a text has no English translation.

## How it is built

- **SwiftUI**, iOS 26.0+, iPhone, portrait, with the system Liquid Glass bars and sheets
- **MVVM-C:** coordinators own the navigation, view models own the state
- **Swift 6** with data-race checks, and no third-party packages
- **String Catalogs** for Bulgarian and English

```
TennisDiary/
├── App/            entry point and root coordinator
├── Models/         plain data and its rules
├── SampleData/     all dummy data
├── DesignSystem/   shared components
├── Features/       Auth, Player, Coach, Profile
└── Resources/      colours, icons, translations
TennisDiaryTests/   unit tests
```

## Documentation

| Read | For |
| --- | --- |
| [Architecture](.claude/docs/architecture.md) | Layers, coordinators, folders |
| [Design system](.claude/docs/design-system.md) | Colours, type, components, Liquid Glass |
| [Tech](.claude/docs/tech.md) | Tools, versions, build settings, tests |
| [Concurrency](.claude/docs/concurrency.md) | Actors and background work |
| [Networking](.claude/docs/networking.md) | The planned API client |
| [Flows](.claude/docs/flows.md) | Steps of the main flows |
| [Localization](.claude/docs/localization.md) | Adding and translating texts |
| [Tasks](.claude/tasks.md) | What is done and what is next |
| [MVP plan](tennis-diary-mvp-plan.md), [profile and sports spec](spec-profile-settings-sports.md) | The product. The spec is newer and wins where they differ |

The `.claude` folder also gives Claude Code its instructions for this project.

## What's next

The API client, real sign-in and loading states come first, once the API exists. Push notifications and subscriptions follow. The full list is in [tasks](.claude/tasks.md).
