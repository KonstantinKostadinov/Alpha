# Tasks

Work top to bottom. A task is done when its check passes. Update the boxes in the same change as the code.

## 1. Project

- [x] **1.1 Multiplatform Xcode project** with only iOS enabled. iOS 26.0, iPhone, portrait. *Check: it builds and does not rotate.*
- [x] **1.2 Swift 6 mode**, main actor by default, approachable concurrency. *Check: builds without warnings.*
- [x] **1.3 Folders, coordinators and the tab structure** for both roles.
- [ ] **1.4 Bundle identifier and team.** It is `com.example.TennisDiary` now. Needed before TestFlight and Sign in with Apple.
- [x] **1.5 Git repository** with a `.gitignore` for Xcode, on GitHub.

## 2. Design system

- [x] **2.1 Colours** with light and dark values, app icon.
- [x] **2.2 Padel symbol** as a custom SF Symbol (regular weight).
- [x] **2.3 Shared components** from `docs/design-system.md`.
- [ ] **2.4 Layered app icon** in Icon Composer, with dark and tinted versions.

## 3. Screens with dummy data

- [x] **3.1 Sign-in:** welcome and role, sport sheet, email login and registration.
- [x] **3.2 Player:** home, training detail, advice, solo session.
- [x] **3.3 Player:** find coaches, coach profile, join with a code.
- [x] **3.4 Coach:** calendar (week, month), new and edit training with all sport rules.
- [x] **3.5 Coach:** players and requests, invite, player progress.
- [x] **3.6 Profile** for both roles: sports, coaches, settings, sign out, delete account.
- [x] **3.7 After the MVP, design only:** paywall, group, ad placeholders.

## 4. Screens that were missing from the design

Designed in the app, steps in `docs/flows.md`.

- [x] **4.1** Coach: training screen, note and advice afterwards, cancel a training
- [x] **4.2** Coach: calendar blocks, also all day and over several days
- [x] **4.3** Player: own log after a training with a coach, edit and delete it
- [x] **4.4** Forgotten password with a code
- [x] **4.5** Notifications behind the bell
- [x] **4.6** Edit profile with photo, and the coach's public profile
- [x] **4.7** Language menu, terms and privacy pages (headings only)
- [x] **4.8** Player's diary: own tab, numbers for 30 days, filters, sessions by month, edit and delete solo sessions

### Design feedback, December 2026

- [x] **4.13** Solo session: who can see it is a checkmark row under the length
- [x] **4.14** Advice split by deadline, yellow for 2 days, red until tomorrow
- [x] **4.15** Phone for coaches (required) and players (optional), only for connected people
- [x] **4.16** Calendar: own month grid with dots for trainings and red blocked days
- [x] **4.17** Message with a request to a coach
- [x] **4.18** Block with its own screen, swipe to delete, cancelling the trainings it covers with a message
- [x] **4.19** Name at email sign-up, city at every sign-up (coach: required, player: optional)

### Decisions and texts still needed

- [ ] **4.9** What happens to a coach's notes and advice when their account is deleted
- [ ] **4.10** Price of the group subscription
- [ ] **4.11** Minimum age of users. Affects sign-up, consent and ads
- [ ] **4.12** Text of the terms and the privacy policy, from a lawyer

## 5. Quality

- [x] **5.1 English:** all texts, sample data, app name, plurals, dates and clock.
- [ ] **5.1b Other languages:** a phone with neither Bulgarian nor English in its list gets Bulgarian. To make that English, the texts in code would have to be English (see `docs/localization.md`).
- [ ] **5.1c Settings link on a real iPhone:** the simulator opens the main Settings page instead of the app's page.
- [ ] **5.2 VoiceOver pass** on a device, both roles.
- [ ] **5.3 Run on iOS 26.0.** Only iOS 27 simulators are installed here.
- [x] **5.4 Light, dark and large text** in the simulator: iPhone SE at the largest size, 17, 17e and 18 Pro Max.
- [ ] **5.5 Search filters at the largest text size:** the system draws the tokens in "Треньори" on top of each other.
- [ ] **5.6 iPhone Duo:** check the side bars and the folded layout.

## 6. Networking (`docs/networking.md`, `docs/concurrency.md`)

Starts when the first API endpoints exist.

- [ ] **6.1 `APIClient` and `Endpoint`** on URLSession. *Check: tests with a `URLProtocol` stub, including a check that decoding is not on the main thread.*
- [ ] **6.2 Token storage:** Keychain behind an `actor`, one shared refresh on 401. *Check: 5 parallel 401s cause 1 refresh.*
- [ ] **6.3 DTOs and services**, one feature at a time: sign-in, profile, trainings, advice, coaches, calendar.
- [ ] **6.4 Loading, empty and error states** with retry on every screen that loads.
- [ ] **6.5 Real sign-in:** `SignInWithAppleButton`, Google, email.
- [ ] **6.6 Delete `SampleData`** from the app target.

## 7. Later

- [ ] **7.1** Push notifications. Ask for permission after the first coach is linked, not at launch
- [ ] **7.2** StoreKit subscriptions, ads with consent
- [ ] **7.3** More platforms: steps in `docs/architecture.md`
