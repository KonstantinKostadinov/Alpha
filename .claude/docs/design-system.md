# Design system

Source: the "Дизайн система" page of https://claude.ai/artifact/1i6k8Sm4XENUuUpzMrLL3o

1. **System components first:** `TabView`, `NavigationStack`, `List(.insetGrouped)`, `Form`, `.searchable`, `.sheet`, `Toggle`, `Stepper`, swipe actions.
2. **Glass only in bars:** toolbar, tab bar, sheets. Everything in the content is solid.
3. **Two brand colours and the ball.** Everything else is a system colour.

## Colours (`Assets.xcassets`)

| Name | Light | Dark | Use |
| --- | --- | --- | --- |
| `AccentColor` (CourtBlue) | `#1C5AA3` | `#6AA6F0` | Buttons, selected tab, links, ticked advice, anything from a coach |
| `OnAccent` | `#FFFFFF` | `#000000` | Text on an accent background |
| `Clay` | `#B0441C` | `#F08A5D` | Anything from the player: solo sessions, ratings |
| `Ball` | `#D6EF3F` | `#D6EF3F` | Highlight only, always as a background: next session, advice due in 2 days, "no plan" or "waiting for a note" in the calendar, −50% |
| `BallInk` | `#1D2608` | `#1D2608` | Text on `Ball` |
| `Danger` | `#D70015` | `#FF6961` | Destructive text and buttons, errors, advice due by tomorrow, a date that is blocked as a whole. System red misses 4.5 : 1 on white |
| `SecondaryText` | `#6C6C70` | `#AEAEB2` | Secondary text. Use instead of `.secondary`, which misses 4.5 : 1 on small text |

Status: `.green` for done. Never colour alone: add an icon or text.

## Type

SF Pro through text styles only, so Dynamic Type works. No fixed font sizes.

| Use | Style |
| --- | --- |
| Screen title | system large title |
| Title in content | `.title.bold()` |
| Prominent section header | `Section(…).headerProminence(.increased)` |
| Row title / text | `.headline` / `.body` |
| Second line in a row | `.subheadline` |
| Section header and footer | `.footnote` |
| Sport tag, legal text | `.caption` |

## Space and shape

- Spacing steps: 4, 8, 12, 16, 20, 28. Prefer the insets `List` and `Form` already have.
- Buttons are capsules. Dates and code tiles use an 8 pt radius. Sheets and sections keep the system shape.
- Touch targets are at least 44 × 44 pt.

## Liquid Glass

- Never call `.glassEffect()` on bars, sheets or rows. The system draws the glass.
- Sheet toolbar: close (xmark) on the left, confirm (checkmark, prominent) on the right.
- Content buttons: `.primaryAction()` for the one main action, `.secondaryAction()` for the rest. They are the system solid styles with a label that stays readable in dark mode.
- Text in a sheet is `.primary`, because secondary text is too faint on glass.
- Ask with `.alert`, not `.confirmationDialog`. On iOS 26+ the dialog is a bubble without "Отказ", and at the largest text size it covers the screen, so there is no way out of it.
- No `toolbarBackground`, no `presentationBackground`.
- iOS 27-only APIs need `if #available(iOS 27.0, *)`.

## Custom components (`DesignSystem/`)

| Component | Use |
| --- | --- |
| `AdaptiveStack` | A row that becomes a column at accessibility text sizes. Use it for anything side by side with text |
| `SportTag`, `SportTags` | Sport label. Show it only if the viewer has more than one sport, or the sport is not theirs (`Sport.needsTag`) |
| `SportPicker` | Multi-choice sports: rows with a checkmark |
| `Monogram` | Grey initials, as in Contacts. Like `SymbolTile`, it stops growing at 1.4× so large text keeps its room |
| `SymbolTile` | 30 pt icon tile, Profile only |
| `RatingStars` | 1–5 stars in Clay, read-only or editable |
| `CodeTiles` | 6-character codes |
| `AdCard` | Placeholder for an AdMob native ad |
| `CodeField` | `CodeTiles` you can type in, with paste and code autofill |
| `Avatar` | Photo, or the `Monogram` when there is none |
| `TrainingSummary`, `PlanRows` | Top and plan of a training, the same for player and coach |
| `StatsRow`, `StatCard` | Numbers in cards, side by side or stacked |
| `MonthGrid`, `DayCell` (`CalendarView.swift`) | Coach calendar. Ours, because no system month picker can colour a date. Dot: a training. Red: the whole day is blocked |
| `PhoneSection`, `PhoneRow` | Phone field with who sees it, and a number that calls on tap |
| `CitySection` | City field with what it is for, at sign-up and in the player's profile |
| `DayBadge` | Weekday over day number, in front of a row |
| `sheetToolbar` | Close and confirm for every form sheet. `hasChanges` asks before throwing text away |
| `padel` | Custom SF Symbol. Tennis is the system `tennisball.fill` |

**Ads:** at most 2 per screen, with content between them, only when the user is a player without a subscription. Never on sign-in, paywall, sheets, profile or coach screens.

## Check every screen

Light and dark, largest text size, a small and a large iPhone, VoiceOver labels on icon-only buttons, and empty, loading and error states where they apply.
