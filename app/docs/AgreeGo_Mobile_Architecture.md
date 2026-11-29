# 📱 AgreeGo — Flutter Mobile App Architecture & Build Guide

*Companion to `AgreeGo_Solution.md`. This document is the single source of truth for building the AgreeGo mobile app (Android + iOS) in Flutter.*

> **How to use this document**
> It contains no source code and no diagrams on purpose. Every section is written so you (or an AI coding tool such as Cursor, Windsurf or GitHub Copilot) can build the app directly from it. Part 17 contains ready-to-paste build prompts, phase by phase. Always paste the **Master Context Prompt** first, then one phase prompt at a time.

---

## Table of Contents

1. Product Recap & Mobile Scope
2. Tech Stack & Packages
3. Architecture Pattern & Layering Rules
4. Design System
5. Directory Structure
6. Data Models
7. Navigation & Route Map
8. Complete App Flow
9. Screen Specifications (all screens)
10. State Management Rules
11. Backend & AI API Contract
12. Realtime Behaviour
13. Privacy Rules
14. Notifications & Deep Links
15. Loading, Empty, Error & Offline Handling
16. Platform Configuration, Testing & Quality Bar
17. Build Prompts (Master + Phase Prompts)
18. Final Acceptance Checklist

---

## 1. Product Recap & Mobile Scope

**AgreeGo** turns messy group preferences (or a raw WhatsApp chat) into one agreed, costed, committed plan. The hard thinking is done by a backend **Decision Engine** (deterministic scoring) plus an **AI layer** (LLM for language understanding). **The mobile app is a client: it never calculates scores, never calls the LLM directly, and never holds API keys.**

### What the mobile app does

- Phone-based sign-in with minimal friction; join groups through invite link or QR code
- Create groups and events; use the one-sentence "What does your group feel like doing?" planner
- Capture each member's constraints in natural language, availability slots and a **private** budget
- Propose ideas and cast **ranked-choice** votes
- Show the Group Fit Score, the "Why this plan?" explanation, Deadlock Resolver compromises and the What-If Simulator
- Import a WhatsApp exported chat and review what the AI extracted
- Lock the plan, collect In / Maybe / Out RSVPs, split the cost, send/collect UPI payments
- Push notifications, calendar add, shareable summary card for WhatsApp

### What stays on the web (out of scope for mobile)

- Rich organizer dashboard analytics
- Admin and bulk-management tools

### The five questions every event must answer

What, When, Where, How much, Who's in. The Event Hub screen always shows the status of these five.

### Event lifecycle states

Draft → Collecting (inputs) → Voting → Locked → Completed. Every screen must behave according to the current state (for example, voting is disabled once the plan is locked).

---

## 2. Tech Stack & Packages

| Concern | Choice | Notes |
|---|---|---|
| Framework | Flutter (latest stable), Dart with sound null safety | Android + iOS |
| State management | **Riverpod** (with code-generation annotations) | One provider family per feature |
| Navigation | **go_router** | Declarative routes, deep links, auth redirect guard |
| Backend / DB / Realtime / Auth | **Supabase** (Postgres, Realtime channels, phone OTP auth) | Row-level security enforced server-side |
| HTTP | **dio** with interceptors | Auth token, retry, error mapping |
| Immutable models | **freezed** + **json_serializable** | All DTOs and domain models |
| Push notifications | **firebase_messaging** + **flutter_local_notifications** | FCM on both platforms |
| UPI payments | **url_launcher** (UPI deep links / intents) | GPay, PhonePe, Paytm and any UPI app |
| Invite links & deep links | **app_links** | Universal links + custom scheme fallback |
| QR | **qr_flutter** (generate), **mobile_scanner** (scan) | |
| File pick | **file_picker** | WhatsApp .txt / .zip import |
| Share | **share_plus** | Invite link, summary card, plan |
| Calendar | **add_2_calendar** | Add locked plan to device calendar |
| Image export | **screenshot** or RepaintBoundary approach via **share_plus** | Shareable summary card |
| Local storage | **shared_preferences** (flags), **flutter_secure_storage** (tokens) | |
| Connectivity | **connectivity_plus** | Offline banner |
| Animations | **flutter_animate**, **lottie** | Score reveal, lock celebration |
| Charts | **fl_chart** | Score breakdown, what-if comparison |
| Fonts | **google_fonts** | Typography in the design system |
| Localization | **flutter_localizations** + **intl** | English first; structure ready for Hindi and Marathi |
| Testing | flutter_test, mocktail, integration_test | |
| Lint | flutter_lints (strict) | |

---

## 3. Architecture Pattern & Layering Rules

**Pattern: Feature-first Clean Architecture.** Each feature owns three layers; shared code lives in `core` and `shared`.

| Layer | Responsibility | May depend on |
|---|---|---|
| **Presentation** | Screens, widgets, controllers (Riverpod notifiers) | Domain only |
| **Domain** | Entities, repository contracts (abstract), use cases | Nothing else |
| **Data** | Repository implementations, remote/local data sources, DTOs and mappers | Domain, core |

### Hard rules

1. Screens never talk to Supabase or dio directly; they only watch controllers.
2. Controllers never import data-layer classes; they call use cases or repository contracts.
3. Every async state is modelled as loading / data / error (Riverpod async values). No raw booleans for loading.
4. No business scoring in Dart. Scores, fairness, compromises and what-if results all come from the backend.
5. Features never import each other's presentation code. Shared widgets go to `shared`.
6. Every user-visible string goes through localization files.
7. All colors, spacing, radii and text styles come from the theme. No hard-coded values in screens.
8. Every list or network-driven screen implements loading, empty, error and success states.

---

## 4. Design System

**Personality:** friendly, social, energetic, trustworthy. It should feel like a group hangout, not a spreadsheet.

### Color roles

| Role | Description |
|---|---|
| Primary | Vibrant indigo-violet; main actions, selected states |
| Secondary | Warm coral; highlights, energy moments, the "Lock plan" accent |
| Success | Green; "In", paid, budget fits |
| Warning | Amber; "Maybe", pending |
| Danger | Red; "Out", hard-constraint conflicts |
| Neutrals | Soft off-white background in light mode, deep slate in dark mode, subtle card surfaces |
| Score gradient | Red → amber → green mapping for fit scores 0–100 |

Light and dark themes are both required, following system setting with a manual override in Settings.

### Typography

One rounded, friendly sans-serif family for headings and a clean sans-serif for body. Scale: display, headline, title, body, label, caption. Numbers (scores, amounts) use tabular figures.

### Spacing, shape, motion

- 4-point spacing scale (4, 8, 12, 16, 24, 32)
- Corner radius: small 8, medium 16, large 24, pill for chips
- Minimum touch target 48 dp
- Motion: short (150 ms) for taps, medium (300 ms) for transitions, long (600 ms+) only for the score reveal and lock celebration. Respect the system "reduce motion" setting.

### Reusable components (live in `shared/widgets`)

| Component | Purpose |
|---|---|
| Primary / secondary / text buttons | With loading state built in |
| Member avatar and avatar stack | Overlapping avatars with "+N" overflow |
| Status chip | Draft, Collecting, Voting, Locked, Completed |
| RSVP chip | In / Maybe / Out |
| Score ring | Circular Group Fit Score with animated fill |
| Score bar row | Labelled horizontal bar (Availability, Budget Fit, Preference, Travel, Fairness) |
| Event card | Title, date, status, member stack, fit score |
| Group card | Name, member count, active event badge |
| Idea card | Title, category icon, cost, location, vote controls |
| Constraint chip | An extracted constraint with type icon, hard/soft indicator, edit/delete |
| Section header | Title with optional action |
| Empty state | Illustration, message, one call-to-action |
| Error state | Message, retry button |
| Skeleton loaders | For lists and cards |
| Bottom sheet scaffold | Consistent handle, title, actions |
| Confirmation dialog | Destructive-action confirmation |
| Offline banner | Slim banner under the app bar |
| Toast / snackbar helper | Success, error, info |
| Countdown label | For RSVP and voting deadlines |

---

## 5. Directory Structure

The tree below is described as nested lists to keep this document free of diagrams. Indentation shows nesting.

**Project root**

- `android/`, `ios/` — platform projects (deep link, permission, notification configuration)
- `assets/`
  - `images/` — illustrations, logos
  - `animations/` — Lottie files (score reveal, lock celebration, empty states)
  - `icons/` — custom category icons
  - `fonts/` — only if fonts are bundled
- `l10n/` — localization source files (English now, Hindi and Marathi ready)
- `test/` — unit and widget tests mirroring `lib/`
- `integration_test/` — end-to-end flows
- `pubspec.yaml`, `analysis_options.yaml`, environment configuration files for dev / staging / prod
- `README.md` — setup instructions

**`lib/` — application code**

- `main.dart`, `main_dev.dart`, `main_prod.dart` — entry points per flavor
- `app/`
  - `app.dart` — root widget (theme, router, localization)
  - `router/` — route names, route table, auth/onboarding redirect guard, deep-link handling
  - `bootstrap/` — startup tasks (Supabase init, Firebase init, secure storage, notification setup)
- `core/`
  - `config/` — environment values, feature flags, constants
  - `theme/` — color schemes, text styles, spacing, shapes, light and dark themes
  - `network/` — dio client, interceptors (auth, logging, retry), API error mapping
  - `error/` — failure types and exception mapping
  - `storage/` — secure and simple storage wrappers
  - `utils/` — date/time formatting, currency (₹) formatting, validators, debouncer, extensions
  - `services/` — notification service, deep-link service, connectivity service, analytics wrapper, calendar service, share service
- `shared/`
  - `widgets/` — the reusable components from Part 4
  - `models/` — cross-feature value objects (Money, TimeSlot, Result wrappers)
  - `providers/` — app-wide providers (current user, connectivity, theme mode, locale)
- `features/` — one folder per feature; each contains `data/`, `domain/`, `presentation/`
  - `onboarding/` — splash, intro carousel
  - `auth/` — phone entry, OTP verification, session handling
  - `profile/` — profile setup, edit profile, settings
  - `home/` — bottom-navigation shell, dashboard
  - `groups/` — group list, create group, join group, group detail, member management, invite sharing
  - `events/` — create event, one-sentence planner, event hub, event list, event state handling
  - `constraints/` — natural-language constraint capture, review/edit of extracted constraints
  - `availability/` — slot picker, overlap view
  - `budget/` — private budget entry
  - `ideas/` — idea list, add/edit idea, AI-suggested ideas
  - `voting/` — ranked-choice voting
  - `recommendation/` — group fit results, why-this-plan, deadlock resolver
  - `whatif/` — what-if simulator
  - `chat_import/` — WhatsApp import upload, processing, review
  - `plan/` — lock plan, final plan, RSVP, calendar add, share summary card
  - `payments/` — cost split, UPI request, payment tracker
  - `notifications/` — in-app notification center, push handling
- Inside every feature:
  - `data/` — `datasources` (remote and local), `models` (DTOs), `mappers`, `repositories` (implementations)
  - `domain/` — `entities`, `repositories` (abstract contracts), `usecases`
  - `presentation/` — `screens`, `widgets` (feature-specific), `controllers` (Riverpod notifiers and state classes)

**Naming conventions**

- Files: snake_case with suffix by role (`_screen`, `_controller`, `_repository`, `_dto`, `_entity`, `_widget`)
- Classes: PascalCase; one public class per file where practical
- Routes: kebab-case path strings defined in one route-names file

---

## 6. Data Models

Domain entities mirror the solution doc's data model. Each field list is in plain words.

| Entity | Key fields | Notes |
|---|---|---|
| **User** | id, name, phone, avatar URL, push token | Phone is never shown to non-members |
| **Group** | id, name, cover/emoji, owner id, member list, invite code, created date | |
| **Member** | user id, role (organizer / member), join date, response status for the active event | |
| **Event** | id, group id, title, status (draft / collecting / voting / locked / completed), voting deadline, RSVP deadline, one-sentence brief (optional), headcount | |
| **Constraint** | id, user id, event id, type (time, budget, category, dietary, travel, vibe, attendance), value, strength (hard / soft), original source text | Budget constraints are private |
| **Idea** | id, event id, title, category, estimated cost, location, duration, proposed by, source (member / AI / compromise) | |
| **Availability** | id, user id, event id, slot start, slot end | |
| **Vote** | id, user id, idea id, rank | Ranks are unique per user per event |
| **ScoreBreakdown** | availability, budget fit, preference, travel, fairness (each 0–100) | Returned by the engine |
| **Recommendation** | idea reference, proposed date and time, cost per head, group fit score, score breakdown, attendee count, runner-up, list of explanation points | |
| **Compromise** | combined idea title(s), time, cost per head, per-member satisfaction list | Generated by the Deadlock Resolver |
| **WhatIfScenario** | scenario description, structured changes (budget cap, member unavailable, slot change), resulting ranked options with deltas, new top recommendation | |
| **ChatImportJob** | id, status (uploaded / parsing / ready / failed), extracted ideas, availability hints, budget mentions, preferences, responders and non-responders | |
| **Plan** | id, event id, idea, date and time, cost per head, fit score, explanation, locked at | |
| **RSVP** | user id, plan id, status (in / maybe / out), responded at | |
| **Payment** | id, user id, plan id, amount, status (pending / marked paid / confirmed), UPI reference | |
| **AppNotification** | id, type, title, body, target route, read flag, created at | |

**Privacy flag:** The budget value of other members is never present in any model delivered to the client. The client only ever receives the aggregate result ("Fits everyone's budget" or "Over budget for N members" without names).

---

## 7. Navigation & Route Map

### Main shell (bottom navigation, 4 tabs)

| Tab | Landing screen |
|---|---|
| **Home** | Dashboard: active events, quick planner |
| **Groups** | Groups list |
| **Activity** | Notification center / pending actions |
| **Profile** | Profile and settings |

A prominent floating action on Home and Groups: **"Plan something"**.

### Route table

| Route | Screen | Requires auth |
|---|---|---|
| `/splash` | Splash | No |
| `/onboarding` | Intro carousel | No |
| `/auth/phone` | Phone entry | No |
| `/auth/otp` | OTP verification | No |
| `/auth/profile-setup` | Profile setup | Yes |
| `/home` | Home dashboard | Yes |
| `/groups` | Groups list | Yes |
| `/groups/create` | Create group | Yes |
| `/groups/join/:code` | Join group (invite link / QR landing) | Yes (login first, then resume) |
| `/groups/scan` | QR scanner | Yes |
| `/groups/:groupId` | Group detail | Yes |
| `/groups/:groupId/members` | Member management | Yes |
| `/groups/:groupId/invite` | Invite sharing (link + QR) | Yes |
| `/events/create` | Create event | Yes |
| `/events/quick-plan` | One-sentence planner | Yes |
| `/events/:eventId` | Event hub | Yes |
| `/events/:eventId/constraints` | My constraints | Yes |
| `/events/:eventId/availability` | My availability | Yes |
| `/events/:eventId/budget` | My private budget | Yes |
| `/events/:eventId/ideas` | Ideas list | Yes |
| `/events/:eventId/ideas/add` | Add idea | Yes |
| `/events/:eventId/vote` | Ranked voting | Yes |
| `/events/:eventId/recommendation` | Group fit results | Yes |
| `/events/:eventId/recommendation/why` | Why this plan | Yes |
| `/events/:eventId/compromise` | Deadlock resolver | Yes |
| `/events/:eventId/what-if` | What-if simulator | Yes |
| `/events/:eventId/import` | WhatsApp import upload | Yes |
| `/events/:eventId/import/:jobId` | Import processing and review | Yes |
| `/events/:eventId/lock` | Lock plan confirmation | Yes (organizer) |
| `/events/:eventId/plan` | Final plan and RSVP | Yes |
| `/events/:eventId/payments` | Cost split and payments | Yes |
| `/events/:eventId/share` | Share summary card | Yes |
| `/notifications` | Notification center (also reachable from Activity tab) | Yes |
| `/settings` | Settings | Yes |

### Redirect rules

1. No session → `/onboarding` (first launch) or `/auth/phone`.
2. Session but incomplete profile → `/auth/profile-setup`.
3. A deep link opened while logged out is remembered, the user logs in, then lands on the remembered destination.
4. Event screens redirect based on state (for example, opening `/vote` after locking sends the user to the final plan with a short message).

---

## 8. Complete App Flow

### 8.1 First-time user (organizer)

1. Splash → intro carousel (3 slides) → phone number → OTP → profile setup (name, avatar).
2. Lands on Home. Empty state offers two big options: **"Create a group"** and **"Plan with one sentence"**.
3. Creates a group → shares the invite link or QR.
4. Creates an event inside the group (or uses the one-sentence planner, or imports a WhatsApp chat).
5. Event Hub opens in **Collecting** state.

### 8.2 Invited friend

1. Taps the invite link in WhatsApp → app opens (or store page if not installed, then the app resumes the invite after install).
2. Phone and OTP sign-in with minimal profile (name only is mandatory).
3. Sees a Join Group preview (group name, members, active event) → taps Join.
4. Lands on that group's active Event Hub with a clear "Your turn" checklist.

### 8.3 Event journey (shared by all members)

1. **Capture** — each member writes constraints, marks availability and enters a private budget (each is a step on the Event Hub checklist).
2. **Propose** — members add ideas; the organizer can request AI-suggested candidates.
3. **Vote** — members rank ideas (ranked choice) before the voting deadline.
4. **Compute** — the organizer (or an automatic trigger once everyone responded or the deadline passed) requests the recommendation.
5. **Recommend** — group fit score, breakdown and "Why this plan?" are shown. If votes are tied or no option clears the threshold, the **Deadlock Resolver** screen is offered instead.
6. **Explore** — the organizer can open the **What-If Simulator** to test changes.
7. **Lock** — the organizer locks the plan; everyone is notified.
8. **Commit** — members tap In / Maybe / Out before the RSVP deadline.
9. **Pay** — cost split is generated; each member pays through UPI and marks it paid; the organizer confirms.
10. **Remind and complete** — reminders go out; after the event the status becomes Completed.

### 8.4 Alternate entry points

- **One-sentence planner:** sentence → ranked plan cards → choose a plan to start voting, or lock directly (organizer).
- **WhatsApp import:** upload → AI parsing → review extracted items → create event pre-filled → recommendation.

### 8.5 Returning user

App opens on Home. A "Needs your action" strip lists every event where the user still has a pending step (constraints missing, vote missing, RSVP missing, payment due), each deep-linking to the right screen.

---

## 9. Screen Specifications

Each specification has: **Purpose, Entry, Layout (top to bottom), Components, Actions, Data, States, Exit.**

---

### 9.1 Splash

- **Purpose:** Initialise the app and decide the first destination.
- **Entry:** App launch.
- **Layout:** Centered logo and tagline "From group-chat chaos to a locked plan".
- **Actions:** None; automatic.
- **Data:** Session check, onboarding-seen flag, profile completeness.
- **States:** Loading only; on failure show retry.
- **Exit:** Onboarding, phone entry, profile setup or Home.

### 9.2 Onboarding Carousel

- **Purpose:** Explain the value in three slides: (1) Share ideas without chat chaos, (2) AI finds the plan that works for everyone, (3) Lock it, split it, go.
- **Layout:** Full-screen illustration, headline, subtitle, page indicators, "Skip" top right, "Next / Get started" bottom.
- **Actions:** Next, Skip, Get started.
- **Exit:** Phone entry. Sets the onboarding-seen flag.

### 9.3 Phone Entry

- **Purpose:** Start sign-in.
- **Layout:** Title "What's your number?", country code selector (default India +91), phone input, helper text about OTP, primary "Send OTP" button, small terms and privacy links.
- **Actions:** Send OTP.
- **Validation:** 10-digit number for +91; button disabled until valid.
- **States:** Sending (button loading), error (invalid number, too many requests).
- **Exit:** OTP verification.

### 9.4 OTP Verification

- **Layout:** Title, masked number with "Edit", six-box OTP input with auto-focus and auto-fill from SMS, resend countdown (30 s), "Verify" button.
- **Actions:** Verify, Resend, Edit number.
- **States:** Verifying, wrong code (inline error with shake), expired code, too many attempts.
- **Exit:** Profile setup (new user) or the remembered destination / Home (returning user).

### 9.5 Profile Setup

- **Layout:** Avatar picker (camera, gallery, or default colored initials), name field (required), optional "Preferred UPI ID" field (stored for payment convenience), "Continue" button.
- **Notes:** The UPI ID is optional here and editable later in Settings.
- **Exit:** Home or the remembered invite destination.

### 9.6 Home (Dashboard) — Tab 1

- **Purpose:** One glance at what needs attention.
- **Layout (top to bottom):**
  1. Greeting header with avatar and notification bell with unread dot
  2. **Quick planner card:** text box "What does your group feel like doing?", example hint text, "Plan it" button → opens the one-sentence planner
  3. **Needs your action** horizontal list: each card shows event title, the missing step and a button that deep-links to the right screen
  4. **Active events** vertical list of event cards (status chip, date, member stack, fit score if available)
  5. **Recent plans** compact list (locked and completed events)
- **Actions:** Plan it, tap any card, pull to refresh, "Plan something" floating action.
- **Empty state:** Illustration with "Create a group" and "Plan with one sentence".
- **Data:** Events across all groups for the user, pending actions list.

### 9.7 Groups List — Tab 2

- **Layout:** Title, search field, list of group cards (name, member count, active event badge, last activity), floating action "New group", secondary icon "Join with code or QR".
- **Actions:** Open group, create group, scan QR, search.
- **Empty state:** "No groups yet" with create and join buttons.

### 9.8 Create Group

- **Layout:** Group name (required), emoji or cover picker, optional description, "Create group" button.
- **After success:** Navigates to Invite Sharing with a success message.
- **Validation:** Name 2–40 characters.

### 9.9 Invite Sharing

- **Purpose:** Get friends in with one tap.
- **Layout:** Group name header, large QR code card, invite link with "Copy" button, primary "Share on WhatsApp" button (opens the system share sheet prioritising WhatsApp), secondary "More options", member joined counter.
- **Actions:** Copy, share, regenerate link (organizer, with confirmation).
- **Data:** Invite code and link.

### 9.10 Join Group (invite landing) and QR Scanner

- **Join landing layout:** Group name and emoji, member avatar stack, current active event title if any, "Join group" primary button, "Not now" text button.
- **Scanner layout:** Full-screen camera view, scan frame, torch toggle, "Enter code manually" link.
- **States:** Invalid or expired code, already a member (go straight to the group), group full if limits apply.
- **Exit:** Group detail (or the active Event Hub when one exists).

### 9.11 Group Detail

- **Layout (top to bottom):**
  1. Header with group name, emoji, member avatar stack, overflow menu (invite, members, leave group)
  2. **Active event card** (large): title, status, progress of the five questions (What / When / Where / How much / Who), primary button to open the hub
  3. Button row: "New event", "Import WhatsApp chat"
  4. **Past events** list
  5. **Members** preview with "See all"
- **Actions:** New event, import chat, open event, invite, view members.
- **Empty state:** "No events yet — start one".

### 9.12 Member Management

- **Layout:** List of members with avatar, name, role badge; organizer sees remove and "make organizer" actions; invite button at top.
- **Rules:** Organizer cannot leave without transferring the role. Removing a member asks for confirmation.

### 9.13 Create Event

- **Layout (top to bottom):**
  1. Event title (required)
  2. Group selector (preselected when coming from a group)
  3. Rough date range (optional start and end date)
  4. Expected headcount (prefilled from the group)
  5. Voting deadline and RSVP deadline pickers (sensible defaults)
  6. Toggle "Let AI suggest ideas"
  7. "Create event" button
- **After success:** Event Hub in Collecting state; if the AI-suggest toggle is on, the Ideas list is prepopulated.
- **Validation:** Deadlines in the future; RSVP deadline after voting deadline.

### 9.14 One-Sentence Planner

- **Purpose:** Innovation #4. Describe the plan in one sentence and get ranked, costed plans.
- **Layout:**
  1. Large multi-line text box with the prompt "What does your group feel like doing?" and example chips ("6 friends, Sunday evening, ₹1000 each, not too far") that fill the box when tapped
  2. Group selector (optional; can create a group afterwards)
  3. "Generate plans" button
  4. **Results:** 3 plan cards (Plan A, B, C) each showing title, day and time, cost range per person, travel estimate, mini score indicators (availability, budget, interest) and two buttons: **Vote** (starts a voting event with these as ideas) and **Lock this plan** (organizer only)
- **States:** Generating (animated skeleton cards with rotating status text such as "Reading your constraints…", "Comparing options…"), error with retry, no good results (suggest relaxing a constraint).
- **Exit:** Event Hub (after Vote) or Final Plan (after Lock).

### 9.15 Event Hub (central screen)

- **Purpose:** Single source of truth. Anyone opening the event should instantly know the current decision and their own next step.
- **Layout (top to bottom):**
  1. App bar with event title, status chip, overflow menu (edit event, share, delete — organizer)
  2. **Current decision banner:** changes with state — "Collecting everyone's inputs (4 of 6 done)", "Voting open — closes in 2 days", "Top pick: Bowling, Saturday 6:30 PM", "Plan locked"
  3. **Your checklist** (the member's own steps): Constraints, Availability, Budget, Ideas (optional), Vote, RSVP, Payment. Each row has status (done / to do / locked) and opens its screen.
  4. **Five-question tracker:** What, When, Where, How much, Who's in — each as a compact tile that is empty, partial or resolved.
  5. **Participation:** member avatar list with a small status dot for each (responded, pending). Organizer gets a "Nudge pending members" button.
  6. **Ideas preview:** top ideas with vote counts hidden until voting rules allow, link to full list
  7. **Recommendation card** (appears once computed): fit score ring, plan title, link to full results
  8. **Organizer action bar (sticky bottom):** state-dependent primary button: "Request AI recommendation", "Open voting", "Lock plan", "Send reminders"
- **Actions:** Open any checklist step, nudge, request recommendation, import chat, open what-if.
- **Realtime:** Participation, banner and recommendation update live.
- **States:** Standard loading skeleton; if the event was deleted, show a message and return to the group.

### 9.16 My Constraints (natural language)

- **Purpose:** Innovation #5. Capture preferences in plain language.
- **Layout (top to bottom):**
  1. Prompt text: "Tell us what works for you"
  2. Multi-line text box with placeholder example ("Free after 6, max ₹800, no outdoor stuff") and an optional voice-input mic button
  3. "Understand" button
  4. **Extracted constraints list** as constraint chips grouped by type (Time, Budget, Category, Dietary, Travel, Vibe, Attendance); each chip shows a hard/soft toggle, edit and delete
  5. "Add another" and "Save constraints" buttons
- **Behaviour:** The text is sent to the AI parser; the response is shown as editable chips. Nothing is saved until the member reviews and taps Save. Budget chips display with a lock icon and a "Only you can see this" note.
- **States:** Parsing (shimmer chips), parse failure (keep text, show retry and manual add), nothing detected (suggest example phrases).
- **Exit:** Back to Event Hub with the checklist row marked done.

### 9.17 My Availability

- **Layout (top to bottom):**
  1. Date strip across the event's date range
  2. Time-slot grid for the selected day (morning, afternoon, evening, night, with fine slots on tap or drag)
  3. Quick actions: "Free all day", "Evenings only", "Copy to all days"
  4. **Group overlap preview** below: a heat-style row per day showing how many members are free (counts only, per-slot, no names unless the member opted in)
  5. "Save availability" button
- **Rules:** Slots can be added and removed; past slots are disabled.

### 9.18 My Budget (private)

- **Layout:** Lock icon header, "Only you can see this" explanation, currency input (₹) with slider and quick-pick chips (₹300, ₹500, ₹800, ₹1000, ₹1500), optional "flexible up to" field, "Save" button.
- **Footer note:** "The group only sees whether a plan fits everyone's budget."
- **Rules:** The value is write-only after saving from the UI of other members (never rendered to anyone else).

### 9.19 Ideas List

- **Layout:** Segment control (All / Mine / AI suggested), list of idea cards (title, category icon, estimated cost, place, duration, proposer avatar, source badge), floating action "Add idea", organizer-only button "Suggest more with AI".
- **Actions:** Open idea details in a bottom sheet, edit/delete own ideas, add idea.
- **Empty state:** "No ideas yet. Add one or let AI suggest some."

### 9.20 Add / Edit Idea

- **Layout:** Title (required), category picker (Food, Movie, Sports, Adventure, Trip, Music, Games, Other), estimated cost per person, location (text with optional map pin), duration, preferred time (optional), notes, "Add idea" button.
- **Validation:** Title required; cost non-negative.

### 9.21 Ranked Voting

- **Purpose:** Capture the intensity of preference through ranked choice.
- **Layout (top to bottom):**
  1. Instruction text "Drag to rank your favourites. Top = most wanted."
  2. Voting deadline countdown
  3. Reorderable list of idea cards with rank numbers and drag handles
  4. Optional "Remove from my ranking" action for ideas the member dislikes (they go to a "not interested" section)
  5. "Submit my ranking" sticky button
- **Rules:** Members can change their ranking until the deadline; the screen shows "Ranking saved" state after submission with an "Edit" option. Voting is read-only after locking.
- **Exit:** Event Hub.

### 9.22 Recommendation (Group Fit Results)

- **Purpose:** Innovations #1 and #2. Show the winning plan and its reasoning.
- **Layout (top to bottom):**
  1. Computing animation on first reveal, then the **Group Fit Score ring** counting up
  2. Recommended plan card: title, date and time, cost per person, "5/5 can attend", "Fits everyone's budget" (no individual detail)
  3. **Score breakdown:** five bar rows — Availability, Budget Fit, Preference, Travel, Group Fairness — each with its percentage
  4. **Runner-up plans** carousel (each with score and a "Compare" action)
  5. Buttons: "Why this plan?", "Try What-If", and organizer-only "Lock this plan"
- **States:** Not computed yet (explain and offer the organizer a compute button), computing, computed, stale (inputs changed since last computation, show a "Recompute" banner), failure.
- **Branching:** If the engine reports a deadlock (tie or low top score), show a prominent banner "We found a compromise" linking to the Deadlock Resolver screen.

### 9.23 Why This Plan?

- **Layout:** Title with the plan name; a checklist of explanation points (each with a green check, an amber caution or a red cross, and one sentence); a "How the score is calculated" expandable section describing the five factors in friendly words; a "Share explanation" button.
- **Notes:** Text comes from the backend. The client only formats it.

### 9.24 Deadlock Resolver

- **Purpose:** Innovation #3.
- **Layout (top to bottom):**
  1. Headline "Votes are split — we found a compromise"
  2. Short summary of the tie (for example, "3 votes Bowling, 3 votes Movie")
  3. **Compromise card(s):** combined plan title (for example, "Movie + Dinner"), day and time, cost per person
  4. **Satisfaction row:** an avatar with a percentage for every member (names visible here, satisfaction is not budget-revealing)
  5. Buttons: "Accept compromise" (starts a confirmation vote or, for the organizer, locks), "See other compromises", "Back to results"
- **States:** Generating, none found (suggest relaxing constraints), accepted.

### 9.25 What-If Simulator

- **Purpose:** Innovation #6. Organizer-focused but viewable by all.
- **Layout (top to bottom):**
  1. Current recommendation summary pinned at the top
  2. **Scenario builder:** quick scenario chips ("Budget drops to ₹500", "Someone can't come Saturday", "Move to Sunday", "Add one more person") plus a free-text scenario box
  3. **Controls:** budget slider, member availability toggles (names shown only for availability, never budget), day selector
  4. **Result comparison:** list of options with old score, new score and an up or down delta indicator; chart showing the shift
  5. **New recommendation** card when the top pick changes
  6. Buttons: "Reset scenario", "Apply as event update" (organizer, with confirmation)
- **Behaviour:** Each change triggers a debounced call to the backend; results animate when they arrive. Scenarios are never persisted unless the organizer applies them.

### 9.26 WhatsApp Import — Upload

- **Purpose:** Innovation #7.
- **Layout (top to bottom):**
  1. Heading "Turn your chat into a plan"
  2. Three-step instruction card with how to export a chat from WhatsApp (open chat, More, Export chat, Without media), shown as numbered steps
  3. "Choose exported file" button (accepts text and zip)
  4. Privacy note: "Your chat is processed to find plans and is not stored after processing" (wording must match actual backend behaviour)
  5. Selected-file preview (name, size) and "Analyse chat" button
- **Validation:** File type, size limit, message count sanity check.
- **Also supports:** Receiving the exported file through the system share sheet (share into AgreeGo) on both platforms.

### 9.27 WhatsApp Import — Processing and Review

- **Processing layout:** Animated progress with stages (Reading messages, Finding ideas, Spotting availability, Detecting budgets, Building plan).
- **Review layout (top to bottom):**
  1. Summary "200 messages → 4 ideas, 6 availability hints, 3 budget mentions"
  2. **Extracted ideas** with accept/reject checkboxes
  3. **Availability hints** per detected participant, editable
  4. **Budget mentions** per detected participant (shown only to the importing organizer; each can be assigned to a member, then becomes that member's private constraint once they confirm in-app)
  5. **Soft preferences and objections** list
  6. **Who hasn't responded** list with a "Nudge them" action
  7. Participant mapping: map each detected chat name to a group member or invite them
  8. "Create event and compute plan" button
- **States:** Parsing failed (explain, allow retry), partial results, nothing found.
- **Exit:** Event Hub of the newly created or updated event, then Recommendation.

### 9.28 Lock Plan (confirmation)

- **Layout:** Summary of the plan (title, date and time, cost per person, attendee estimate), editable final tweaks (confirm date, time, venue text), cost per person with equal or custom split toggle, "Notify everyone" note, RSVP deadline, slide-to-lock or hold-to-lock button.
- **Rules:** Organizer only; confirmation required; irreversible except through "Unlock and reopen" in the plan screen overflow (organizer, with a warning that RSVPs reset).
- **After success:** Lock celebration animation, then Final Plan.

### 9.29 Final Plan and RSVP

- **Layout (top to bottom):**
  1. "Plan locked" banner with a lock icon
  2. Plan card: title, date, time, venue, cost per person, fit score
  3. **RSVP section:** three large buttons In / Maybe / Out with the member's current choice highlighted; changing the choice is allowed until the RSVP deadline
  4. **Attendance list:** avatars grouped under In, Maybe, Out, Pending
  5. Buttons: "Add to calendar", "Share summary card", "Open payments"
  6. "Why this plan?" link
- **Rules:** Out members are excluded from the cost split automatically (backend recalculates and notifies).

### 9.30 Payments

- **Purpose:** Split and collect.
- **Layout (top to bottom):**
  1. Total cost and cost per person
  2. Split mode (equal / custom — custom editable by the organizer only)
  3. **Your payment card:** amount due, "Pay with UPI" button (opens the user's UPI app via deep link with payee, amount and note prefilled), "I've paid" button to mark paid with an optional reference
  4. **Who has paid tracker:** list of members with status chips (pending / marked paid / confirmed); the organizer can confirm or send a reminder per member
  5. Organizer payee UPI ID line (editable by the organizer)
- **States:** No UPI app installed (offer copy-UPI-ID fallback), payment failed or cancelled, everyone paid celebratory state.
- **Rules:** The app never processes the money itself; it only launches UPI apps and tracks status.

### 9.31 Share Summary Card

- **Layout:** Preview of a branded image card (event title, date, time, place, cost per person, "N confirmed"), template choices (light, dark, colorful), buttons "Share to WhatsApp", "Save image", "More".
- **Notes:** The card is rendered locally from plan data and shared as an image with the event link as caption.

### 9.32 Activity / Notification Center — Tab 3

- **Layout:** Segmented control (Needs action / All), grouped list by day; each item has an icon by type, message, relative time, unread dot; tapping deep-links to the relevant screen; "Mark all as read".
- **Empty state:** "You're all caught up".

### 9.33 Profile — Tab 4

- **Layout:** Avatar, name, phone (masked), UPI ID, stats (events planned, plans attended), buttons Edit profile, Settings, Help and feedback, Log out.

### 9.34 Edit Profile

- **Layout:** Avatar change, name, UPI ID, "Save".

### 9.35 Settings

- **Sections:** Appearance (light / dark / system), Language, Notifications (per type toggles: voting reminders, RSVP reminders, payment reminders, plan changes), Privacy (explanation of private budgets, data export, delete account), About (version, terms, privacy policy, licenses), Log out.

---

## 10. State Management Rules

- One Riverpod controller per screen or per tightly related group of screens; controller state is an immutable object or an async value.
- **Providers by scope:**
  - App-wide: session, current user, theme mode, locale, connectivity
  - Per group: group detail, members
  - Per event (parameterised by event id): event, my checklist, ideas, my constraints, my availability, my vote ranking, recommendation, plan, RSVPs, payments
- **Derived state:** The "Needs your action" list and the Event Hub checklist are computed from event-scoped providers, never stored separately.
- **Refresh strategy:** Pull to refresh everywhere; realtime subscriptions (Part 12) update providers automatically; after any write, invalidate the affected providers.
- **Optimistic updates:** Allowed only for RSVP, vote re-ordering and marking notifications read, with rollback on failure and a visible error message.
- **Debouncing:** Free-text AI calls only on explicit button press; What-If calls debounced by 500 ms.
- **Disposal:** Event-scoped providers are auto-disposed when the user leaves the event.

---

## 11. Backend & AI API Contract

The mobile app consumes these capabilities. Endpoint names are indicative; keep them in one constants file so they can be aligned with the backend.

| Capability | Method and path (indicative) | Input | Output |
|---|---|---|---|
| Send OTP / verify | Supabase phone auth | Phone, code | Session |
| Create / list groups | `POST/GET /groups` | Name, emoji | Group(s) |
| Join by code | `POST /groups/join` | Invite code | Group |
| Create event | `POST /events` | Title, group, dates, deadlines | Event |
| Event detail | `GET /events/{id}` | — | Event with participation summary and checklist state |
| Parse constraints | `POST /events/{id}/constraints/parse` | Free text | Structured constraints (not yet saved) |
| Save constraints | `PUT /events/{id}/constraints/me` | Reviewed list | Saved list |
| Save availability | `PUT /events/{id}/availability/me` | Slots | Saved slots |
| Save private budget | `PUT /events/{id}/budget/me` | Amount, flexibility | Success only |
| Ideas | `GET/POST /events/{id}/ideas` | Idea fields | Idea(s) |
| AI idea suggestions | `POST /events/{id}/ideas/suggest` | — | Candidate ideas |
| Submit ranking | `PUT /events/{id}/votes/me` | Ordered idea ids | Success |
| Compute recommendation | `POST /events/{id}/recommendation` | — | Recommendation or deadlock flag |
| Get recommendation | `GET /events/{id}/recommendation` | — | Recommendation, freshness flag |
| Why this plan | Included in recommendation payload | — | Explanation points |
| Deadlock compromise | `POST /events/{id}/compromise` | — | List of compromises |
| What-if | `POST /events/{id}/what-if` | Structured scenario or text | Scenario result |
| Quick plan | `POST /quick-plan` | Sentence, optional group | 3 ranked plans |
| Chat import | `POST /events/{id}/import` then `GET /import/{jobId}` | File | Job status and extracted data |
| Confirm import | `POST /import/{jobId}/confirm` | Accepted items, participant mapping | Populated event |
| Lock plan | `POST /events/{id}/lock` | Plan details, split mode | Plan |
| Unlock plan | `POST /events/{id}/unlock` | — | Event reopened |
| RSVP | `PUT /plans/{id}/rsvp/me` | in / maybe / out | RSVP |
| Payments | `GET /plans/{id}/payments`, `PUT /payments/{id}` | Status, reference | Payment(s) |
| Nudge | `POST /events/{id}/nudge` | Member ids | Success |
| Notifications | `GET /notifications`, `PUT /notifications/read` | — | List |
| Register push token | `PUT /devices` | FCM token | Success |

### Contract rules

- All requests carry the user's access token; token refresh handled by the interceptor.
- Errors arrive in a consistent shape (code, human message, optional field errors) and are mapped to typed failures.
- Long operations (chat import, compute) are asynchronous: start the job, then poll or subscribe for status. Polling interval 2 seconds with a maximum wait, then a friendly timeout message.
- The server must never return other members' budgets or raw private constraints; the client must also never log them.

---

## 12. Realtime Behaviour

Subscribe (through Supabase Realtime) when the Event Hub or a related screen is open; unsubscribe on exit.

| Subscription | Effect on UI |
|---|---|
| Event row changes | Status chip and banner update (for example, Locked) |
| Participation changes | Avatar status dots and "X of Y done" counters |
| Ideas inserted / updated | Ideas list and preview |
| Recommendation or plan changes | Recommendation card, "stale" banner, final plan |
| RSVP changes | Attendance list |
| Payment changes | Paid tracker |

If a subscription drops, show the offline banner and resubscribe with backoff; on reconnect, refetch the screen's data.

---

## 13. Privacy Rules

1. A member's budget is visible only to that member on the client. All group-facing budget information is aggregate: "Fits everyone's budget" or "Over budget for N people".
2. Free-text constraint source text is private to its author. Others see only the effect (for example, in satisfaction percentages).
3. WhatsApp chat content must not be stored in app logs, analytics or crash reports. Show the privacy note on the upload screen and keep it truthful.
4. Phone numbers are never shown to other members unless the user chooses to share.
5. Analytics events must never include budget values, constraint text or chat content.
6. Account deletion removes the user's constraints, budget, votes and personal profile data.

---

## 14. Notifications & Deep Links

### Push notification types

| Type | Trigger | Opens |
|---|---|---|
| Invite accepted | A friend joins | Group detail |
| Your turn | Event created and the member has pending inputs | Event Hub |
| Voting open / closing soon | Voting opens; 24 h and 2 h before deadline | Ranked voting |
| Recommendation ready | Engine finished | Recommendation |
| Compromise found | Deadlock detected | Deadlock Resolver |
| Plan locked | Organizer locked | Final Plan |
| RSVP reminder | Before RSVP deadline | Final Plan |
| Payment request / reminder | Plan locked; due date approaches | Payments |
| Payment received | Member marked paid | Payments |
| Plan changed / unlocked | Organizer edits | Final Plan or Event Hub |

### Handling rules

- Foreground: show an in-app banner and update the Activity badge.
- Background / terminated: tapping the notification navigates through the router to the target route stored in the payload.
- Ask for notification permission at a meaningful moment (after joining or creating a first group), not on first launch.

### Deep links

- Invite link opens the Join Group screen (or installs the app and then resumes).
- Event link opens the Event Hub; plan link opens the Final Plan.
- Unknown or expired links open Home with an explanatory message.

---

## 15. Loading, Empty, Error & Offline Handling

| Situation | Behaviour |
|---|---|
| Initial load | Skeleton loaders matching the layout |
| Empty lists | Empty-state component with one clear action |
| Network error | Inline error state with Retry; do not blank the screen if cached data exists |
| Offline | Offline banner; read cached last-known event, group and plan data; writes are disabled with a clear message except for drafts |
| AI timeout or failure | Preserve the user's input, show a friendly message and a manual fallback (for example, add constraints manually) |
| Permission denied (camera, files, notifications) | Explain why it is needed and offer a button to open system settings |
| Session expired | Silent refresh; if it fails, sign out with a message and return to phone entry, preserving the intended destination |
| Stale data | "Updated just now / Pull to refresh" and the stale-recommendation banner |

Every user-facing error message must be human and actionable, never a raw error string.

---

## 16. Platform Configuration, Testing & Quality Bar

### Platform configuration

- **Android:** minimum SDK suitable for current stable Flutter; intent filters for invite links and for receiving shared text/zip files; queries declaration so UPI apps can be detected; notification channel setup; camera and file permissions.
- **iOS:** associated domains for universal links; URL schemes for UPI apps (declared so they can be opened); camera usage description; push notification capability and background modes; share extension or document types for receiving the WhatsApp export.
- **Flavors:** dev, staging, prod with separate backend URLs and Firebase projects.

### Testing

- Unit tests for mappers, validators, formatters and controllers.
- Widget tests for each shared widget and key screens in loading, empty, error and success states.
- Integration tests for: sign-in, create group, join via code, constraint capture, ranked voting, recommendation display, lock plan, RSVP and payment marking (against a mocked backend).

### Quality bar

- Zero analyzer warnings.
- Smooth 60 fps lists; images cached; no unbounded rebuilds.
- Accessibility: semantic labels, sufficient contrast, scalable fonts up to 200%, screen reader order.
- Cold start under 2 seconds on a mid-range device.
- No hard-coded strings, colors or spacing in screens.

---

## 17. Build Prompts

> **Usage:** Paste the **Master Context Prompt** at the start of every new chat or agent session. Then paste exactly one Phase Prompt. After each phase, run the app, fix issues, commit to Git, and only then move on. Where a prompt says "see the architecture doc", attach or reference this document and `AgreeGo_Solution.md`.

---

### 17.0 Master Context Prompt (paste first, every session)

> You are a senior Flutter engineer building **AgreeGo**, an event co-planning mobile app for friend groups, powered by a backend AI Group Decision Engine. Read the attached **AgreeGo_Mobile_Architecture.md** and **AgreeGo_Solution.md** fully before writing anything.
>
> Follow these non-negotiable rules:
> 1. Use feature-first clean architecture exactly as defined in the architecture doc (data, domain, presentation per feature; shared code in core and shared).
> 2. Use Riverpod for state, go_router for navigation, dio for HTTP, Supabase for auth, database and realtime, freezed and json_serializable for models.
> 3. The app is a thin client: never compute fit scores, fairness, compromises or what-if results in Dart, and never call an LLM directly. Call the backend endpoints from the API contract section.
> 4. Budgets are private. Never display, log or transmit another member's budget. Group-facing budget information is aggregate only.
> 5. Every screen implements loading, empty, error and success states. Use skeleton loaders, not spinners, for content areas.
> 6. No hard-coded colors, text styles, spacing or user-visible strings. Use the theme and localization files.
> 7. Keep widgets small and reusable; put shared widgets in shared/widgets.
> 8. Do not add packages beyond the list in the doc without explaining why.
> 9. After each task, list the files you created or changed, and list any assumption you made. If something in the doc is ambiguous, state your assumption and continue rather than stopping.
> 10. Keep code analyzer-clean, null-safe and documented where logic is non-obvious.
>
> Confirm you understand by summarising the architecture, the layering rules and the privacy rules in five lines. Then wait for the phase prompt.

---

### 17.1 Phase 1 — Project Foundation

> Phase 1: set up the project foundation for AgreeGo.
>
> 1. Create the Flutter project with flavors (dev, staging, prod), environment configuration, and the exact directory structure from Part 5 of the architecture doc (create every folder listed, with placeholder files only where necessary so folders are tracked).
> 2. Add the packages listed in Part 2 and configure analysis options with strict lints.
> 3. Build the **theme system** from Part 4: light and dark color schemes using the color roles, typography scale, spacing scale, shapes, and component themes (buttons, inputs, cards, chips, bottom sheets, dialogs, app bars, navigation bar).
> 4. Build the **bootstrap** sequence: environment load, Supabase init, Firebase init, secure storage, notification service registration.
> 5. Build the core network layer: dio client with auth interceptor, retry on transient errors, logging in debug only, and mapping of backend errors to typed failures. Ensure the logger never prints request or response bodies for budget and constraint endpoints.
> 6. Set up localization with English strings and the structure for Hindi and Marathi.
> 7. Create the app root with theme mode, locale and router wired up, and a placeholder splash screen.
>
> Acceptance: the app runs on Android and iOS in all three flavors, switches between light and dark themes, and shows the splash screen with no analyzer warnings.

---

### 17.2 Phase 2 — Shared UI Component Library

> Phase 2: build every reusable component listed in Part 4 under shared/widgets.
>
> For each component: support light and dark themes, accessibility labels, and sensible parameters (no hard-coded text). Components: primary/secondary/text buttons with built-in loading state, member avatar and avatar stack with overflow, status chip, RSVP chip, animated score ring, score bar row, event card, group card, idea card, constraint chip with hard/soft toggle, section header, empty state, error state with retry, skeleton loaders (list and card variants), bottom sheet scaffold, confirmation dialog, offline banner, snackbar helper and countdown label.
>
> Also create a hidden **component gallery screen** (reachable only in dev flavor) that shows every component in every state so it can be reviewed visually. Write widget tests for each component's key states.
>
> Acceptance: the gallery renders all components in light and dark mode with no overflow errors on small (360 dp) and large screens.

---

### 17.3 Phase 3 — Navigation, Authentication and Profile

> Phase 3: implement navigation, authentication and profile features.
>
> 1. Build the full **route table and redirect guard** from Part 7: onboarding flag, session check, profile completeness, and remembered deep-link destination after login. Build the bottom navigation shell with the four tabs (Home, Groups, Activity, Profile), keeping each tab's navigation state.
> 2. Implement screens per Part 9: **Splash (9.1), Onboarding (9.2), Phone Entry (9.3), OTP Verification (9.4), Profile Setup (9.5), Profile (9.33), Edit Profile (9.34), Settings (9.35)**.
> 3. Auth feature: domain entities, repository contract, Supabase phone OTP implementation, session persistence in secure storage, silent token refresh, sign-out.
> 4. OTP screen: six-box input with SMS auto-fill, resend countdown, inline errors, attempt limits.
> 5. Settings: theme mode, language, notification toggles (stored locally and synced to the backend), delete account flow with confirmation.
>
> Acceptance: a new user can sign up, finish profile, restart the app and remain signed in; sign-out returns to phone entry; deep link remembered across login works with a test route.

---

### 17.4 Phase 4 — Groups and Invites

> Phase 4: implement the groups feature.
>
> Build screens per Part 9: **Groups List (9.7), Create Group (9.8), Invite Sharing (9.9), Join Group and QR Scanner (9.10), Group Detail (9.11), Member Management (9.12)**.
>
> Requirements: full three-layer feature structure; invite link generation and sharing with share_plus; QR generation and scanning; deep link handling with app_links so an invite link opens the Join screen even from a terminated state; organizer role rules (cannot leave without transferring, removal confirmations); realtime member count updates; all empty, loading and error states.
>
> Acceptance: user A creates a group and shares the link; user B opens the link on another device, signs in, joins, and both see each other in the member list instantly.

---

### 17.5 Phase 5 — Events, Event Hub and Home Dashboard

> Phase 5: implement events and the central Event Hub, then the Home dashboard.
>
> Build screens per Part 9: **Create Event (9.13), Event Hub (9.15), Home Dashboard (9.6)**, and the event section of Group Detail (active event card, past events).
>
> Event Hub requirements: current-decision banner that changes with the event state; per-member checklist derived from event-scoped providers; five-question tracker; participation list with status dots; organizer sticky action bar whose primary action depends on state; realtime updates for event and participation changes; "Nudge pending members" action.
>
> Home requirements: quick planner card (navigates to the planner with the typed text), "Needs your action" list derived from all active events, active events list, recent plans list, pull-to-refresh.
>
> Acceptance: with two test accounts, changes by one account (for example, completing a step) reflect on the other's Event Hub within a couple of seconds, and the Home action strip links to the correct step screens.

---

### 17.6 Phase 6 — Input Capture (Constraints, Availability, Budget)

> Phase 6: implement the member input screens.
>
> Build per Part 9: **My Constraints (9.16), My Availability (9.17), My Budget (9.18)**.
>
> Constraints: free-text box with optional voice input, "Understand" button calling the parse endpoint, results shown as editable constraint chips grouped by type with hard/soft toggles, nothing saved until the user taps Save; graceful fallback to manual adding on parse failure.
>
> Availability: date strip, slot grid by day, quick actions (free all day, evenings only, copy to all days), and the group overlap preview showing counts only.
>
> Budget: private input with slider and quick-pick chips, clear "only you can see this" messaging, aggregate-only confirmation text afterward.
>
> Privacy check: add a test proving no screen outside My Budget ever renders a budget value, and that logs never contain constraint text or budgets.
>
> Acceptance: completing the three screens marks all three checklist rows as done on the Event Hub for that member only.

---

### 17.7 Phase 7 — Ideas and Ranked Voting

> Phase 7: implement ideas and voting.
>
> Build per Part 9: **Ideas List (9.19), Add / Edit Idea (9.20), Ranked Voting (9.21)**.
>
> Ideas: segmented filtering (All, Mine, AI suggested), detail bottom sheet, own-idea editing, organizer "Suggest more with AI" calling the suggestion endpoint, source badges.
>
> Voting: drag-to-reorder ranking, "not interested" section, deadline countdown, submit and edit-until-deadline behaviour, read-only after lock, optimistic re-ordering with rollback on failure.
>
> Acceptance: three test accounts can add ideas, rank them differently, and the Event Hub participation indicators update live; voting becomes read-only after the deadline passes.

---

### 17.8 Phase 8 — Recommendation, Explanation and Deadlock Resolver

> Phase 8: implement the AI result screens.
>
> Build per Part 9: **Recommendation (9.22), Why This Plan? (9.23), Deadlock Resolver (9.24)**.
>
> Recommendation: compute request and polling flow, a computing animation, animated score ring reveal, five-factor score bars (fl_chart or custom), runner-up carousel with compare action, stale-data banner when inputs changed after computation, and branching to the Deadlock Resolver when the backend flags a tie or low score.
>
> Explanation: render the server-provided explanation points with check, caution and cross icons; expandable "How the score is calculated" section in plain language; share action.
>
> Deadlock Resolver: compromise cards with per-member satisfaction, accept action (starts a confirmation vote, or locks if organizer), "see other compromises".
>
> Remember: do not calculate any score in Dart. If the backend is unavailable during development, create a clearly named mock repository implementing the same contract, switchable by a flavor flag.
>
> Acceptance: the full path from voting to recommendation to compromise works against the mock and against the real endpoints without code changes in the UI layer.

---

### 17.9 Phase 9 — One-Sentence Planner and What-If Simulator

> Phase 9: implement the two innovation screens.
>
> Build per Part 9: **One-Sentence Planner (9.14), What-If Simulator (9.25)**.
>
> Planner: example chips, optional group selector, generation with rotating status messages and skeleton plan cards, three result plan cards with Vote and Lock actions (Lock only for organizers), no-result handling.
>
> What-If: scenario chips, free-text scenario box, budget slider and member availability toggles (never reveal other members' budgets), 500 ms debounce on calls, animated up/down deltas, comparison chart, new-recommendation highlight, reset, and organizer-only "Apply as event update" with confirmation. Scenario state must never be persisted unless applied.
>
> Acceptance: dragging the budget slider updates results smoothly without flooding the backend, and cancelling in-flight requests when new ones start works correctly.

---

### 17.10 Phase 10 — WhatsApp Chat Import

> Phase 10: implement the WhatsApp import feature.
>
> Build per Part 9: **WhatsApp Import Upload (9.26)** and **Import Processing and Review (9.27)**.
>
> Requirements: file picker for text and zip; also accept the file through the platform share sheet (configure Android intent filters and iOS document types per Part 16); client-side validation (type, size); upload then asynchronous job polling with staged progress UI; review screen with accept/reject for ideas, editable availability hints, participant-to-member mapping, non-responder list with nudge action, and the confirm step that creates or updates the event.
>
> Privacy: never log file contents or extracted text; show the privacy note exactly as the backend behaviour allows; delete any temporary local copy of the file after upload.
>
> Acceptance: importing a sample exported chat produces a reviewed, pre-filled event ready for recommendation, and a failed parse gives a retry path without losing the selected file.

---

### 17.11 Phase 11 — Lock Plan, RSVP, Payments and Sharing

> Phase 11: implement commitment and money screens.
>
> Build per Part 9: **Lock Plan (9.28), Final Plan and RSVP (9.29), Payments (9.30), Share Summary Card (9.31)**.
>
> Lock: organizer-only hold-to-lock confirmation with equal/custom split choice, celebration animation, unlock-and-reopen with RSVP-reset warning.
>
> RSVP: In/Maybe/Out buttons with optimistic update, deadline enforcement, grouped attendance list, add-to-calendar.
>
> Payments: UPI deep link launch with prefilled payee, amount and note using url_launcher; fallback to copy UPI ID when no UPI app is available; "I've paid" marking; organizer confirmation and per-member reminder; paid tracker with realtime updates; recalculation display when members mark Out. The app must never handle money itself.
>
> Share card: render a branded image locally from plan data in three templates, share through share_plus with the event link as caption.
>
> Acceptance: end to end with three accounts — lock plan, RSVP, pay via UPI intent (test mode), see statuses update live.

---

### 17.12 Phase 12 — Notifications and Activity

> Phase 12: implement push notifications and the Activity tab.
>
> Build per Part 9: **Activity / Notification Center (9.32)** and finish the notification system from Part 14.
>
> Requirements: FCM token registration and refresh, notification permission request at the right moment, foreground banners, background and terminated tap handling that navigates through the router using the payload's target route, notification channels on Android, unread badge on the Activity tab and Home bell, mark-as-read behaviour, and notification preferences synced with Settings.
>
> Acceptance: every notification type in Part 14 opens the correct screen from all three app states (foreground, background, terminated).

---

### 17.13 Phase 13 — Polish, Offline, Accessibility and Release Readiness

> Phase 13: polish and harden the app.
>
> 1. Audit every screen against Part 15: confirm loading, empty, error, offline and stale states exist and look consistent.
> 2. Implement the offline banner and read-only cached viewing for events, groups and plans.
> 3. Accessibility pass: semantic labels, focus order, contrast, text scaling up to 200%, reduced-motion handling.
> 4. Performance pass: avoid unnecessary rebuilds, cache images, check list performance, measure cold start.
> 5. Privacy audit against Part 13: search the codebase and logs for any place a budget, constraint text or chat content could leak; fix and add tests.
> 6. Write the integration tests listed in Part 16.
> 7. Prepare release: app icons, splash, store metadata checklist, permission rationale strings, versioning, README with setup instructions.
>
> Deliver a final report listing known limitations and any deviations from the architecture doc.

---

### 17.14 Reusable Utility Prompts (use anytime)

**Add a new screen**
> Add a new screen following the architecture doc: create it in the correct feature's presentation folder, add its route to the route table, create its controller with loading, empty, error and success states, use only shared widgets and theme tokens, and add widget tests. The screen spec is: (paste spec).

**Fix a bug**
> Here is the bug: (describe, include steps and logs). First explain the root cause in two sentences without changing code. Then propose the smallest fix that respects the layering rules and the privacy rules. Then apply it and add a regression test.

**Review before commit**
> Review the changes since the last commit against the architecture doc: layering violations, hard-coded values, missing states, privacy leaks, missing tests, accessibility gaps. List findings by severity and fix the high-severity ones.

**Refactor safely**
> Refactor (area) without changing behaviour. Keep public contracts stable, keep all tests passing, and list every file touched.

**Mock backend mode**
> Make sure every repository has a mock implementation honouring the same contract and that a flavor flag switches between mock and real. The mock must return realistic sample data including deadlock, empty and error cases.

---

## 18. Final Acceptance Checklist

**Core flow**
- [ ] A new user can sign up, create a group, invite a friend and have the friend join from a link
- [ ] Both members complete constraints, availability and a private budget
- [ ] Ideas can be added; AI suggestions appear
- [ ] Ranked voting works and respects the deadline
- [ ] Recommendation shows score, breakdown, runner-ups and explanation
- [ ] A tie leads to the Deadlock Resolver and a compromise can be accepted
- [ ] What-If Simulator updates results smoothly
- [ ] One-sentence planner returns ranked plans
- [ ] WhatsApp chat import produces a reviewed, pre-filled event
- [ ] Plan can be locked; RSVP works; calendar add works
- [ ] Cost split, UPI launch, paid tracker and confirmation work
- [ ] Summary card can be shared to WhatsApp
- [ ] Push notifications deep-link correctly from all app states

**Quality**
- [ ] Every screen has loading, empty, error and success states
- [ ] Light and dark themes both polished
- [ ] No hard-coded colors, strings or spacing
- [ ] No analyzer warnings; tests pass
- [ ] Accessible at large font sizes with a screen reader

**Privacy**
- [ ] No other member's budget appears anywhere on the client
- [ ] No budget, constraint text or chat content in logs, analytics or crash reports
- [ ] Account deletion removes personal data

**Release**
- [ ] Android and iOS builds succeed in prod flavor
- [ ] Permissions have clear rationale strings
- [ ] README explains setup, flavors and the mock backend switch

---

*End of document — AgreeGo Flutter Mobile Architecture & Build Guide*
