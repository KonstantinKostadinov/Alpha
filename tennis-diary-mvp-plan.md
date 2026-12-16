# Tennis Diary MVP Plan

Last updated: 5 December 2026

> **Context for a Claude session:** this is the agreed MVP plan for a tennis diary mobile app. Product decisions are final (see "Decisions" at the end). The tech stack, data model and estimate are proposals that can still be refined. No repository or code exists yet. Next step: set up the iOS, Android and Node.js repositories and start Phase 1.

## Summary

The MVP is a shared practice diary. Each coach schedules sessions, attaches a plan, and sends advice the player follows before the next practice. A player finds coaches in the app or joins one by invite code, and can have several, including more than one tennis coach, and every one of them sees the player's full progress, including solo practice the player logs alone. Two native apps (SwiftUI on iOS, Jetpack Compose on Android), in English and Bulgarian, talk to one Node.js API backed by MongoDB.

**In scope for MVP**

- Coach and player accounts; players sign up on their own and find coaches through in-app search, or join with an invite code
- Shared progress: every coach of a player sees all of that player's sessions, logs and advice
- Coach calendar: sessions for each player, plus the coach's own blocks (court bookings, time off)
- Session plan written by the coach and visible to the player before the session
- Coach advice ("homework") the player can tick off before the next practice
- Player log after each coached session, and solo practice logs without a coach
- Push notifications for new sessions, plans and advice
- English and Bulgarian in both apps

**Out of scope for MVP**

- Recurring sessions (each session is created on its own) and offline use
- Match play, scores and stats
- Video, wearables and stroke analytics
- Payments, booking by the player, group sessions and academies
- Web app and chat
- Sync with Google or Apple calendars (a later phase)

## User roles

There are two roles, and each account picks one at sign-up. A coach can have many players, and a player can have many coaches, including several tennis coaches, or a tennis and a fitness coach. All of a player's coaches see the player's whole history; each coach edits only their own work.

| Role | Can do | Cannot do |
| --- | --- | --- |
| Coach | Keep a public profile, accept or decline join requests, invite players, manage their calendar and blocks, write plans and advice for their own sessions, read the player's full history from all coaches and solo practice | Edit another coach's sessions, plans or advice; edit a player's log; see another coach's calendar blocks |
| Player | Find coaches by search and send join requests, or join by invite code, see upcoming sessions and plans from every coach, tick off advice, log coached sessions and solo practice | Create or move coached sessions, edit a coach's plans |

**How they connect:** in two ways. A player searches coaches by name, city or club, opens a coach's profile and taps "Request to join", and the coach accepts or declines. Or the coach taps "Invite player" and shares a 6-character code or link that the player enters. Coaches show up in search only after they turn on their public profile (assumption: no vetting of coaches in the MVP). A player can link to as many coaches as they like. When a coach removes a player, or a player leaves a coach, that coach loses access to the player's history, and the player's other coaches keep theirs.

## Core screens and flows

The MVP has 13 screens. Both apps share sign-in, session detail and advice; the rest is split by role.

| Screen | Role | What it shows and does |
| --- | --- | --- |
| Sign in / sign up | Both | Email or Apple/Google sign-in, pick Coach or Player, pick English or Bulgarian |
| Find coaches | Player | Search by name, city or club; results show photo, club, city and specialties |
| Coach profile | Both | Coach edits bio, club, city, specialties and a show-in-search switch; player views it and taps Request to join |
| Join coach | Player | Enter an invite code and confirm the coach's name; repeat for each coach |
| Calendar | Coach | Week and month view of sessions and the coach's own blocks; tap a slot to add either; filter by player |
| Edit block | Coach | Court booking, time off or other: start, end, note |
| Players | Coach | Join requests to accept or decline, list of linked players, invite button, last session and open advice count per player |
| Player progress | Coach | One player's timeline across all coaches and solo practice: sessions, logs and advice done, each labelled by coach |
| Edit session | Coach | Date, time, length, location, player, and the plan (focus, drills, goals) |
| Home | Player | Next sessions from every coach with their plans, open advice to follow, latest coach notes |
| Log practice | Player | Solo practice: date, length, what they worked on, rating, notes, and a switch to share it with coaches or keep it private |
| Session detail | Both | Plan, coach notes after the session, player log; coach adds notes, player adds log |
| Advice | Both | Coach writes advice tied to a session; player ticks items as done before the next practice |

**The weekly loop:**

1. Coach creates a session in the calendar and writes its plan.
2. Player gets a push notification and reads the plan on Home.
3. After the session, the coach writes notes and advice for next time.
4. Player logs how it went and ticks off advice items during the week.
5. Each coach sees the player's logs, solo practice and advice from all coaches before planning the next session, and the loop repeats.

## Data model

Five MongoDB collections cover the MVP. Coaches and players are linked many-to-many through a link collection. Each session holds its plan and notes inside the same document, because they are always read together; advice is a separate collection so a player's open advice from every coach is one query.

| Collection | Key fields | Relationships and indexes |
| --- | --- | --- |
| users | _id, role (coach / player), display_name, avatar_url, time_zone, language (en / bg), push_token; coaches only: profile { bio, city, club, specialties[], listed } | One per account; a text index on coach name, city and club powers search |
| coach_players | _id, coach_id, player_id, status (requested / invited / active / declined / removed), requested_by (player / coach), invite_code, created_at | Many-to-many link; unique on coach_id + player_id |
| sessions | _id, player_id, coach_id (null for solo), kind (coached / solo), visibility (shared / private, solo only), starts_at, duration_min, location, status (planned / done / cancelled); plan { focus, drills[], goals }; notes [ { author_id, kind (coach_note / player_log), body, rating 1–5 } ] | Plan and notes embedded; indexed on player_id + starts_at and coach_id + starts_at |
| advice_items | _id, session_id, player_id, coach_id, text, due_by (next session), done_at | Written by a coach, ticked by the player; indexed on player_id + done_at |
| calendar_blocks | _id, coach_id, starts_at, ends_at, kind (court booking / time off / other), note | A coach's own time; never shown to players |

Access rules: a player sees all of their own data. While a link is active, the coach sees every session, plan, log and advice item of that player, including other coaches' sessions and notes and any solo practice the player shared, but edits only their own. Private solo logs are visible only to the player. Calendar blocks are visible only to the coach who made them. Times are stored in UTC and shown in each user's time zone.

## Backend: Node.js API

The backend is a Node.js app in TypeScript: a REST API over MongoDB that both native apps call. One OpenAPI spec, generated from the API's route schemas, gives typed clients for Swift and Kotlin so the three codebases stay in step.

| Layer | Choice | Why |
| --- | --- | --- |
| Runtime | Current Node.js LTS + TypeScript | Long support window, one language across the API |
| Framework | Fastify | Schema validation on every route; emits the OpenAPI spec |
| Database | MongoDB Atlas + Mongoose | Document model fits sessions with embedded plans and notes; schemas and validation in Mongoose; text index for coach search |
| Auth | Email + password (argon2), Sign in with Apple, Google sign-in verified on the server; short-lived JWT access tokens + refresh tokens | Apple requires Sign in with Apple when other social logins are offered |
| Access rules | Every query scoped to the caller's coach–player links in one service layer, with tests for cross-account access | The API is the only gate to the data |
| Push | Firebase Cloud Messaging for both platforms (relays to APNs on iOS), sent through the firebase-admin SDK | One integration for two platforms |
| Background jobs | Agenda job queue stored in the same MongoDB | Push sends and reminders without extra infrastructure |
| Hosting | Docker image on a managed host (Render, Railway or Fly.io) with MongoDB Atlas; staging + production | No servers to patch |

**API surface for the MVP:**

- `POST /auth/signup`, `/auth/login`, `/auth/apple`, `/auth/google`, `/auth/refresh`
- `GET /me`, `PATCH /me` (role, name, time zone, language, push token, coach profile)
- `GET /coaches/search?q=&city=` and `GET /coaches/:id/profile` (player)
- `POST /join-requests` (player asks to join a coach), `PATCH /join-requests/:id` (coach accepts or declines)
- `POST /invites` (coach gets a code), `POST /invites/accept` (player joins)
- `GET /players`, `DELETE /players/:id` (coach); `GET /coaches`, `DELETE /coaches/:id` (player)
- `GET /players/:id/timeline` (coach: the player's history across all coaches and shared solo practice)
- `GET /sessions?from=&to=&player=`, `POST /sessions` (coached by a coach, solo by a player), `PATCH /sessions/:id`
- `PUT /sessions/:id/plan`
- `POST /sessions/:id/notes` (coach note or player log)
- `POST /sessions/:id/advice`, `PATCH /advice/:id` (player ticks done)
- `GET /blocks?from=&to=`, `POST /blocks`, `PATCH /blocks/:id`, `DELETE /blocks/:id` (coach)

**Updates without realtime:** the apps refresh when opened and when a push arrives. Live sockets are not needed for the MVP.

**Client stack:** SwiftUI + URLSession and Swift concurrency on iOS 17+; Jetpack Compose + Retrofit/OkHttp and coroutines on Android 8+ (API 26). Tokens live in the iOS Keychain and in Keystore-backed storage on Android.

**Languages:** both apps ship in English and Bulgarian, using String Catalogs on iOS and string resources on Android. The API stores each user's language and sends push notification text in it. Text that coaches and players write is shown as written.

## Phased build order

Build in four phases, with the API endpoints for each phase landing first and iOS and Android following side by side, so all three reach every gate together. The coach side comes first because the player screens only have content once sessions and plans exist.

| Phase | Work | Gate before the next phase |
| --- | --- | --- |
| 1. Foundation | Node API + MongoDB, schemas + access rules, sign-in on both apps, pick coach or player, find coach + invite (search, join requests, invite codes) | Accounts are linked |
| 2. Coach calendar | Players + own blocks, week and month views, create/edit/cancel sessions, session plan editor | Coach plans a week |
| 3. Player loop | Player home, session detail, advice tick-off, player + solo logs, shared progress view | Weekly loop works |
| 4. Notify and beta | Push via APNs + FCM, Bulgarian translation, TestFlight + Play internal testing, partner coach beta | Ready for stores |

Rough estimate: about 2 weeks per phase with one developer each for iOS, Android and the Node.js API, plus about 2 weeks for coach search and join requests, multiple coaches, solo logs, calendar blocks and the second language, so a beta in about 10 weeks. Without a dedicated backend developer, add 2–3 weeks. The partner coach can try each phase on TestFlight and Google Play internal testing as it lands, not only at the end.

## Decisions

Decided on 5 December 2026:

| Question | Decision |
| --- | --- |
| Platforms | iOS and Android, both fully native (Swift / Kotlin) |
| Backend | Node.js app |
| Database | MongoDB |
| More than one coach per player | Yes, including several tennis coaches; all of them see the player's progress and what they worked on |
| Finding coaches | Players sign up on their own and find coaches in the app |
| Coach notes seen by the player's other coaches | Yes |
| Solo practice logs | Yes |
| Private solo logs | The player chooses per solo log: shared with their coaches or private |
| Non-player blocks in the coach calendar | Yes |
| Recurring sessions | Not for now |
| Offline use on court | Not needed for the MVP; the apps need a connection |
| Languages | English and Bulgarian |
| Beta testers | Yes; the coach is a partner in the project |
