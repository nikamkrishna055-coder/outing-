# 🗄️ AgreeGo — Firebase Firestore Schema

> Database design for the AgreeGo Event Co-Planning Platform (Flutter + Next.js, shared Firebase backend).
> Derived from `AgreeGo_Solution.md` — Section 8 (Data Model) expanded into a full Firestore schema.

---

## 1. Design Principles

| # | Principle | Why |
|---|---|---|
| 1 | **Event-centric hierarchy** — almost everything hangs under `events/{eventId}` | Votes, ideas, availability, plans, and payments are always read in the context of one event, so a single listener gives live plan status |
| 2 | **Subcollections for unbounded lists, arrays for small bounded lists** | Avoids the 1 MiB document limit and write contention |
| 3 | **Doc ID = `uid` where a user can only have one doc** | Enforces uniqueness (one vote set, one RSVP, one availability doc per user) with no extra query |
| 4 | **Private data lives in its own docs** | Firestore reads are per-document, so budgets (privacy-aware) can't be hidden by field — they must be separated |
| 5 | **LLM understands, engine decides** | LLM output is stored as structured `constraints`; the deterministic engine writes `scores` and `plans`. Clients never write engine output |
| 6 | **Selective denormalization** | Counters and display names are duplicated to avoid N+1 reads on dashboards |
| 7 | **Anonymous Auth for guests** | "No mandatory sign-up friction" — invitees get a Firebase anonymous `uid`, which can later be linked to phone/Google |

### Conventions

| Item | Convention |
|---|---|
| Timestamps | Firestore `Timestamp` (`createdAt`, `updatedAt` on every doc) |
| Money | Integer in **paise** (₹750 → `75000`) with `currency: "INR"` — avoids float errors in splits |
| Enums | Lowercase snake_case strings |
| Doc IDs | Auto-ID unless stated otherwise |
| Soft delete | `deletedAt: Timestamp \| null` where history matters |
| Written by | 👤 client · ⚙️ backend (Cloud Functions / Admin SDK only) |

---

## 2. Collection Hierarchy

```
users/{uid}
 ├── devices/{deviceId}
 └── notifications/{notificationId}

groups/{groupId}
 └── members/{uid}

invites/{inviteCode}

events/{eventId}
 ├── participants/{uid}
 ├── constraints/{constraintId}          🔒 owner-only read
 ├── ideas/{ideaId}
 ├── availability/{uid}
 ├── votes/{uid}
 ├── scores/{ideaId}                     ⚙️ engine output
 ├── plans/{planId}
 │    ├── rsvps/{uid}
 │    └── payments/{uid}
 └── simulations/{simulationId}          (What-If)

chatImports/{importId}
```

**Entity mapping from the original data model**

| Original entity | Firestore location |
|---|---|
| User | `users/{uid}` |
| Group | `groups/{groupId}` + `groups/{groupId}/members/{uid}` |
| Event | `events/{eventId}` |
| Constraint | `events/{eventId}/constraints/{constraintId}` |
| Idea | `events/{eventId}/ideas/{ideaId}` |
| Availability | `events/{eventId}/availability/{uid}` |
| Vote | `events/{eventId}/votes/{uid}` |
| Plan | `events/{eventId}/plans/{planId}` |
| RSVP | `events/{eventId}/plans/{planId}/rsvps/{uid}` |
| Payment | `events/{eventId}/plans/{planId}/payments/{uid}` |
| *(new)* Invite, Participant, Score, Simulation, ChatImport, Notification, Device | see below |

---

## 3. Collections & Attributes

### 3.1 `users`
**Path:** `users/{uid}` · **Doc ID:** Firebase Auth `uid`
One profile per person (registered or anonymous).

| Field | Type | Req | Description |
|---|---|---|---|
| `name` | string | ✅ | Display name |
| `phone` | string \| null | | E.164 format, e.g. `+919876543210` |
| `email` | string \| null | | Optional |
| `avatarUrl` | string \| null | | Profile image (Firebase Storage URL) |
| `upiId` | string \| null | | Used for UPI deep-link payment requests |
| `isAnonymous` | boolean | ✅ | `true` for guest invitees not yet linked to an account |
| `dietaryTags` | string[] | | Default prefs, e.g. `["vegetarian"]` — prefilled into constraints |
| `defaultCity` | string \| null | | Helps AI suggest local venues |
| `groupIds` | string[] | | Denormalized list of groups joined (for quick dashboard load) |
| `settings.pushEnabled` | boolean | | Notification preference |
| `settings.emailEnabled` | boolean | | Notification preference |
| `settings.locale` | string | | e.g. `en-IN` |
| `createdAt` | timestamp | ✅ | |
| `updatedAt` | timestamp | ✅ | |
| `lastActiveAt` | timestamp | | |

#### 3.1.1 `users/{uid}/devices`
**Doc ID:** FCM token hash or device ID — for push notifications.

| Field | Type | Req | Description |
|---|---|---|---|
| `fcmToken` | string | ✅ | Firebase Cloud Messaging token |
| `platform` | enum | ✅ | `android` \| `ios` \| `web` |
| `appVersion` | string | | |
| `createdAt` | timestamp | ✅ | |
| `lastSeenAt` | timestamp | | Used to prune stale tokens |

#### 3.1.2 `users/{uid}/notifications`
In-app notification feed (⚙️ written by backend).

| Field | Type | Req | Description |
|---|---|---|---|
| `type` | enum | ✅ | `invite` \| `new_idea` \| `voting_open` \| `plan_recommended` \| `plan_locked` \| `rsvp_reminder` \| `payment_request` \| `payment_reminder` |
| `title` | string | ✅ | |
| `body` | string | ✅ | |
| `eventId` | string \| null | | Deep-link target |
| `groupId` | string \| null | | |
| `planId` | string \| null | | |
| `isRead` | boolean | ✅ | Default `false` |
| `createdAt` | timestamp | ✅ | |

---

### 3.2 `groups`
**Path:** `groups/{groupId}`
A friend group that can plan many events together.

| Field | Type | Req | Description |
|---|---|---|---|
| `name` | string | ✅ | e.g. "College Gang" |
| `description` | string \| null | | |
| `avatarUrl` | string \| null | | |
| `ownerId` | string | ✅ | `uid` of creator / organizer |
| `memberCount` | number | ✅ | Denormalized counter |
| `memberIds` | string[] | ✅ | Denormalized, used by security rules and `array-contains` queries (keep ≤ ~100) |
| `inviteCode` | string | ✅ | Current active invite code (points to `invites/{code}`) |
| `homeCity` | string \| null | | Default location context for AI suggestions |
| `activeEventCount` | number | | Denormalized |
| `createdAt` | timestamp | ✅ | |
| `updatedAt` | timestamp | ✅ | |
| `deletedAt` | timestamp \| null | | Soft delete |

#### 3.2.1 `groups/{groupId}/members`
**Doc ID:** member `uid`

| Field | Type | Req | Description |
|---|---|---|---|
| `uid` | string | ✅ | Same as doc ID |
| `displayName` | string | ✅ | Denormalized from `users` |
| `avatarUrl` | string \| null | | Denormalized |
| `role` | enum | ✅ | `owner` \| `admin` \| `member` |
| `status` | enum | ✅ | `active` \| `left` \| `removed` |
| `joinedVia` | enum | ✅ | `created` \| `invite_link` \| `qr_code` \| `chat_import` |
| `joinedAt` | timestamp | ✅ | |
| `leftAt` | timestamp \| null | | |

---

### 3.3 `invites`
**Path:** `invites/{inviteCode}` · **Doc ID:** short random code (also used in shareable link / QR)
Supports link / QR join for both groups and single events.

| Field | Type | Req | Description |
|---|---|---|---|
| `type` | enum | ✅ | `group` \| `event` |
| `groupId` | string | ✅ | |
| `eventId` | string \| null | | Set when `type = event` |
| `createdBy` | string | ✅ | `uid` |
| `expiresAt` | timestamp \| null | | `null` = never expires |
| `maxUses` | number \| null | | `null` = unlimited |
| `useCount` | number | ✅ | Default `0` |
| `isActive` | boolean | ✅ | Organizer can revoke |
| `createdAt` | timestamp | ✅ | |

---

### 3.4 `events`
**Path:** `events/{eventId}`
The core planning unit. Holds the **live plan status** — the single source of truth.

| Field | Type | Req | Description |
|---|---|---|---|
| `groupId` | string | ✅ | Parent group |
| `title` | string | ✅ | e.g. "Saturday hangout" |
| `description` | string \| null | | |
| `organizerId` | string | ✅ | `uid` |
| `status` | enum | ✅ | `draft` \| `voting` \| `locked` \| `completed` \| `cancelled` |
| `createdFrom` | enum | ✅ | `manual` \| `one_sentence_prompt` \| `chat_import` |
| `originalPrompt` | string \| null | | The "One Sentence → Plan" input, e.g. *"6 friends, Sunday evening, around ₹1000 each…"* |
| `chatImportId` | string \| null | | Link to `chatImports` if imported |
| `participantIds` | string[] | ✅ | Denormalized, for security rules and "my events" queries |
| `participantCount` | number | ✅ | |
| `dateRange.start` | timestamp \| null | | Window in which the event may happen |
| `dateRange.end` | timestamp \| null | | |
| `locationHint` | string \| null | | Area / city |
| `budgetHint.min` | number \| null | | Organizer's rough range (paise) — *public*, not individual budgets |
| `budgetHint.max` | number \| null | | |
| `currency` | string | ✅ | `INR` |
| `weights.availability` | number | ✅ | `w1` of Group Fit Score (default `0.30`) |
| `weights.budget` | number | ✅ | `w2` (default `0.25`) |
| `weights.preference` | number | ✅ | `w3` (default `0.20`) |
| `weights.travel` | number | ✅ | `w4` (default `0.10`) |
| `weights.fairness` | number | ✅ | `w5` (default `0.15`) |
| `votingDeadline` | timestamp \| null | | |
| `rsvpDeadline` | timestamp \| null | | |
| `topIdeaId` | string \| null | | ⚙️ Current leading idea (denormalized from `scores`) |
| `topFitScore` | number \| null | | ⚙️ 0–100 |
| `isDeadlocked` | boolean | ✅ | ⚙️ `true` when engine detects a tie |
| `recommendedPlanId` | string \| null | | ⚙️ Latest AI-recommended plan |
| `lockedPlanId` | string \| null | | Set when organizer taps **Lock Plan** |
| `lockedAt` | timestamp \| null | | |
| `lastEngineRunAt` | timestamp \| null | | ⚙️ |
| `engineStatus` | enum | ✅ | ⚙️ `idle` \| `running` \| `error` |
| `stats.ideaCount` | number | | Denormalized |
| `stats.voteCount` | number | | Denormalized |
| `stats.constraintSubmittedCount` | number | | How many members have submitted constraints |
| `stats.rsvpIn` / `rsvpMaybe` / `rsvpOut` | number | | Denormalized from RSVPs of locked plan |
| `calendarEventId` | string \| null | | If synced to Google Calendar |
| `createdAt` | timestamp | ✅ | |
| `updatedAt` | timestamp | ✅ | |
| `completedAt` | timestamp \| null | | |

#### 3.4.1 `events/{eventId}/participants`
**Doc ID:** `uid`. Per-event membership + progress tracker ("who still needs to respond").

| Field | Type | Req | Description |
|---|---|---|---|
| `uid` | string | ✅ | |
| `displayName` | string | ✅ | Denormalized |
| `avatarUrl` | string \| null | | Denormalized |
| `role` | enum | ✅ | `organizer` \| `participant` |
| `status` | enum | ✅ | `invited` \| `joined` \| `declined` |
| `hasSubmittedConstraints` | boolean | ✅ | |
| `hasSubmittedAvailability` | boolean | ✅ | |
| `hasVoted` | boolean | ✅ | |
| `isPlaceholder` | boolean | ✅ | `true` when created from chat import for someone who hasn't joined yet |
| `importedName` | string \| null | | Name as seen in WhatsApp chat (for placeholder → real user linking) |
| `joinedAt` | timestamp \| null | | |
| `lastRespondedAt` | timestamp \| null | | |

#### 3.4.2 `events/{eventId}/constraints` 🔒
Structured constraints produced from **natural-language input** (Innovation #5) or the manual form.
Private budgets live here — see [Privacy Model](#5-privacy-model-budgets).

| Field | Type | Req | Description |
|---|---|---|---|
| `userId` | string | ✅ | Owner |
| `type` | enum | ✅ | `budget_max` \| `time_window` \| `date_unavailable` \| `category_include` \| `category_exclude` \| `dietary` \| `travel_max` \| `vibe` \| `indoor_outdoor` \| `custom` |
| `operator` | enum | ✅ | `lte` \| `gte` \| `eq` \| `in` \| `not_in` |
| `value` | map | ✅ | Type-dependent payload — examples below |
| `strength` | enum | ✅ | `hard` (disqualify / heavy penalty) \| `soft` (weighted score) |
| `weight` | number | | Soft-constraint intensity, e.g. `+++` → `3` |
| `sourceText` | string | ✅ | Original raw sentence the user wrote |
| `source` | enum | ✅ | `manual` \| `llm_text` \| `chat_import` |
| `confidence` | number \| null | | 0–1, LLM extraction confidence |
| `visibility` | enum | ✅ | `private` (owner + engine only) \| `group` |
| `isActive` | boolean | ✅ | User can disable without deleting (feeds What-If) |
| `createdAt` | timestamp | ✅ | |
| `updatedAt` | timestamp | ✅ | |

**`value` payload examples**

| Raw message | `type` | `operator` | `strength` | `value` |
|---|---|---|---|---|
| *"free after 6"* | `time_window` | `gte` | `hard` | `{ "time": "18:00" }` |
| *"not more than ₹800"* | `budget_max` | `lte` | `hard` | `{ "amount": 80000 }` |
| *"no outdoor activity"* | `indoor_outdoor` | `eq` | `hard` | `{ "outdoor": false }` |
| *"something adventurous"* | `vibe` | `eq` | `soft` | `{ "tag": "adventure" }` + `weight: 3` |
| *"vegetarian"* | `dietary` | `eq` | `hard` | `{ "diet": "vegetarian" }` |
| *"hate long travel"* | `travel_max` | `lte` | `soft` | `{ "minutes": 25 }` |

#### 3.4.3 `events/{eventId}/ideas`
Activity proposals — by members, the AI, or the Deadlock Resolver.

| Field | Type | Req | Description |
|---|---|---|---|
| `title` | string | ✅ | e.g. "Bowling" |
| `description` | string \| null | | |
| `category` | enum | ✅ | `food` \| `movie` \| `sports` \| `adventure` \| `trip` \| `concert` \| `games` \| `outdoor` \| `chill` \| `other` |
| `tags` | string[] | | `["indoor", "adventure", "vegetarian_friendly"]` |
| `isIndoor` | boolean \| null | | |
| `estCostPerHead` | number | ✅ | Paise |
| `estCostMin` / `estCostMax` | number \| null | | Range, if applicable |
| `durationMinutes` | number \| null | | |
| `location.name` | string \| null | | Venue name |
| `location.address` | string \| null | | |
| `location.geo` | geopoint \| null | | For travel-time calculation |
| `location.placeId` | string \| null | | Google Places ID |
| `suggestedSlots` | array<map> | | `[{ start: Timestamp, end: Timestamp }]` proposer's preferred times |
| `proposedBy` | string | ✅ | `uid`, or `"ai"` |
| `source` | enum | ✅ | `member` \| `ai_suggested` \| `ai_compromise` \| `chat_import` |
| `compositeOf` | string[] \| null | | Idea IDs combined (e.g. `Movie + Dinner`) — set for `ai_compromise` |
| `status` | enum | ✅ | `active` \| `withdrawn` \| `disqualified` |
| `disqualifiedReason` | string \| null | | ⚙️ e.g. "Exceeds budget cap for 2 members" (does **not** name individuals) |
| `rankSummary.firstChoiceCount` | number | | Denormalized from votes |
| `rankSummary.avgRank` | number \| null | | |
| `createdAt` | timestamp | ✅ | |
| `updatedAt` | timestamp | ✅ | |

#### 3.4.4 `events/{eventId}/availability`
**Doc ID:** `uid`. One doc per member; slots stored as an array (bounded, atomic update).

| Field | Type | Req | Description |
|---|---|---|---|
| `userId` | string | ✅ | |
| `slots` | array<map> | ✅ | `[{ start: Timestamp, end: Timestamp, level: "free" \| "maybe" }]` |
| `sourceText` | string \| null | | Original natural-language availability, e.g. "free Saturday after 6" |
| `source` | enum | ✅ | `manual` \| `llm_text` \| `chat_import` |
| `createdAt` | timestamp | ✅ | |
| `updatedAt` | timestamp | ✅ | |

#### 3.4.5 `events/{eventId}/votes`
**Doc ID:** `uid`. Ranked-choice ballot — one doc per member (re-voting overwrites; atomic, no duplicates).

| Field | Type | Req | Description |
|---|---|---|---|
| `userId` | string | ✅ | |
| `rankedIdeaIds` | string[] | ✅ | Ordered best → worst; index 0 = rank 1 |
| `vetoIdeaIds` | string[] | | Ideas the member strongly refuses (optional) |
| `createdAt` | timestamp | ✅ | |
| `updatedAt` | timestamp | ✅ | |

#### 3.4.6 `events/{eventId}/scores` ⚙️
**Doc ID:** `ideaId`. Engine output — **Group Fit Score** and **"Why This Plan?"** data. Clients read only.

| Field | Type | Req | Description |
|---|---|---|---|
| `ideaId` | string | ✅ | Same as doc ID |
| `groupFitScore` | number | ✅ | 0–100 |
| `breakdown.availability` | number | ✅ | 0–100 |
| `breakdown.budgetFit` | number | ✅ | 0–100 (aggregate only — no individual budgets) |
| `breakdown.preference` | number | ✅ | 0–100 |
| `breakdown.travel` | number | ✅ | 0–100 |
| `breakdown.fairness` | number | ✅ | 0–100 (`1 − variance`) |
| `weightsUsed` | map | ✅ | Snapshot of `event.weights` at run time (reproducibility) |
| `memberSatisfaction` | map<uid, number> | ✅ | Per-member 0–100 (used by Deadlock Resolver UI) |
| `bestSlot.start` / `bestSlot.end` | timestamp \| null | | Best overlapping slot |
| `attendableCount` | number | ✅ | e.g. `5` of `5` |
| `isDisqualified` | boolean | ✅ | Hard constraint violated |
| `violatedHardCount` | number | | Count only, no identities |
| `explanation` | array<map> | ✅ | "Why Bowling won" — `[{ icon: "check", text: "Fits all 5 members' budgets" }]` |
| `explanationSummary` | string \| null | | LLM-written prose summary |
| `rank` | number | ✅ | Position in current leaderboard |
| `engineVersion` | string | ✅ | |
| `computedAt` | timestamp | ✅ | |

#### 3.4.7 `events/{eventId}/plans`
Candidate and final plans. A recommended plan becomes `locked` when the organizer confirms.

| Field | Type | Req | Description |
|---|---|---|---|
| `ideaId` | string | ✅ | Winning idea |
| `title` | string | ✅ | Denormalized, e.g. "Bowling — Saturday 6:30 PM" |
| `startAt` | timestamp | ✅ | |
| `endAt` | timestamp \| null | | |
| `venue.name` | string \| null | | |
| `venue.address` | string \| null | | |
| `venue.geo` | geopoint \| null | | |
| `costPerHead` | number | ✅ | Paise |
| `totalCost` | number | ✅ | Paise |
| `splitType` | enum | ✅ | `equal` \| `custom` |
| `fitScore` | number | ✅ | 0–100 |
| `explanation` | array<map> | ✅ | Copied from `scores/{ideaId}.explanation` |
| `runnerUpIdeaId` | string \| null | | e.g. Movie |
| `origin` | enum | ✅ | `engine_top` \| `deadlock_compromise` \| `what_if` \| `organizer_manual` |
| `status` | enum | ✅ | `recommended` \| `locked` \| `superseded` \| `cancelled` |
| `lockedBy` | string \| null | | `uid` of organizer |
| `lockedAt` | timestamp \| null | | |
| `rsvpSummary.in` / `maybe` / `out` / `pending` | number | ✅ | Denormalized counters |
| `paymentSummary.collected` | number | | Paise collected so far |
| `paymentSummary.paidCount` | number | | |
| `paymentSummary.pendingCount` | number | | |
| `shareCardUrl` | string \| null | | Generated summary card image for WhatsApp |
| `calendarEventId` | string \| null | | |
| `createdAt` | timestamp | ✅ | |
| `updatedAt` | timestamp | ✅ | |

##### `events/{eventId}/plans/{planId}/rsvps`
**Doc ID:** `uid` (one RSVP per member per plan)

| Field | Type | Req | Description |
|---|---|---|---|
| `userId` | string | ✅ | |
| `status` | enum | ✅ | `in` \| `maybe` \| `out` \| `pending` |
| `note` | string \| null | | Optional reason |
| `respondedAt` | timestamp \| null | | |
| `reminderCount` | number | | Auto-reminders sent so far |
| `lastReminderAt` | timestamp \| null | | |
| `updatedAt` | timestamp | ✅ | |

##### `events/{eventId}/plans/{planId}/payments`
**Doc ID:** `uid` (one payment obligation per member per plan)

| Field | Type | Req | Description |
|---|---|---|---|
| `userId` | string | ✅ | Payer |
| `payeeId` | string | ✅ | `uid` collecting the money (usually organizer) |
| `amount` | number | ✅ | Paise owed |
| `currency` | string | ✅ | `INR` |
| `status` | enum | ✅ | `pending` \| `requested` \| `marked_paid` \| `confirmed` \| `waived` \| `refunded` |
| `method` | enum \| null | | `upi` \| `cash` \| `other` |
| `upiDeepLink` | string \| null | | GPay / PhonePe / Paytm intent URL |
| `upiRefId` | string \| null | | Transaction reference entered / captured |
| `requestedAt` | timestamp \| null | | |
| `markedPaidAt` | timestamp \| null | | Payer self-reports |
| `confirmedAt` | timestamp \| null | | Payee confirms |
| `reminderCount` | number | | |
| `updatedAt` | timestamp | ✅ | |

#### 3.4.8 `events/{eventId}/simulations`
**What-If Simulator** (Innovation #6). Ephemeral scenarios — never mutate real data. Set a TTL policy on `expiresAt`.

| Field | Type | Req | Description |
|---|---|---|---|
| `createdBy` | string | ✅ | Organizer `uid` |
| `label` | string | | e.g. "What if budget drops to ₹500?" |
| `overrides.budgetCap` | number \| null | | Paise |
| `overrides.excludedUserIds` | string[] | | "What if Riya can't come?" |
| `overrides.excludedSlots` | array<map> | | |
| `overrides.weights` | map \| null | | |
| `results` | array<map> | ✅ | `[{ ideaId, fitScore, delta, direction: "up"\|"down"\|"same" }]` |
| `newTopIdeaId` | string \| null | | Recommendation under this scenario |
| `status` | enum | ✅ | `pending` \| `done` \| `error` |
| `createdAt` | timestamp | ✅ | |
| `expiresAt` | timestamp | ✅ | TTL field |

---

### 3.5 `chatImports`
**Path:** `chatImports/{importId}`
**WhatsApp Chat Import** (Innovation #7). Raw files go to Firebase Storage; extracted data is stored here.

| Field | Type | Req | Description |
|---|---|---|---|
| `uploadedBy` | string | ✅ | `uid` |
| `groupId` | string \| null | | |
| `eventId` | string \| null | | Event auto-created from import |
| `storagePath` | string | ✅ | `chat-imports/{uid}/{importId}.txt` (or `.zip`) |
| `fileName` | string | ✅ | |
| `fileType` | enum | ✅ | `txt` \| `zip` |
| `status` | enum | ✅ | `uploaded` \| `parsing` \| `parsed` \| `failed` |
| `errorMessage` | string \| null | | |
| `messageCount` | number \| null | | |
| `dateRange.start` / `dateRange.end` | timestamp \| null | | Span of imported messages |
| `detectedParticipants` | array<map> | | `[{ name, messageCount, hasResponded, mappedUid }]` — drives "who still needs to respond" |
| `extracted.ideas` | array<map> | | `[{ title, mentionedBy, sourceMessage }]` |
| `extracted.availability` | array<map> | | `[{ name, text, parsedSlots }]` |
| `extracted.budgets` | array<map> | | `[{ name, amount }]` 🔒 treated as private on import into `constraints` |
| `extracted.preferences` | array<map> | | Soft preferences and objections |
| `extracted.unresolvedNames` | string[] | | Participants who haven't responded |
| `rawTextDeleted` | boolean | ✅ | `true` once the raw chat is purged (privacy) |
| `createdAt` | timestamp | ✅ | |
| `completedAt` | timestamp \| null | | |
| `expiresAt` | timestamp | ✅ | TTL — auto-delete import record and raw file |

---

## 4. Example Documents

**`events/evt_8f2k` (status: voting)**
```json
{
  "groupId": "grp_a1",
  "title": "Saturday hangout",
  "organizerId": "uid_riya",
  "status": "voting",
  "createdFrom": "one_sentence_prompt",
  "originalPrompt": "6 friends, Sunday evening, around ₹1000 each, something fun but not too far.",
  "participantIds": ["uid_riya", "uid_aman", "uid_neha"],
  "participantCount": 3,
  "currency": "INR",
  "weights": { "availability": 0.30, "budget": 0.25, "preference": 0.20, "travel": 0.10, "fairness": 0.15 },
  "topIdeaId": "idea_bowling",
  "topFitScore": 91,
  "isDeadlocked": false,
  "lockedPlanId": null,
  "engineStatus": "idle"
}
```

**`events/evt_8f2k/constraints/c_01`** 🔒
```json
{
  "userId": "uid_aman",
  "type": "budget_max",
  "operator": "lte",
  "value": { "amount": 80000 },
  "strength": "hard",
  "sourceText": "I'm free after 6 but don't want to spend more than ₹800.",
  "source": "llm_text",
  "confidence": 0.97,
  "visibility": "private",
  "isActive": true
}
```

**`events/evt_8f2k/scores/idea_bowling`** ⚙️
```json
{
  "groupFitScore": 91,
  "breakdown": { "availability": 92, "budgetFit": 100, "preference": 84, "travel": 90, "fairness": 91 },
  "attendableCount": 5,
  "isDisqualified": false,
  "explanation": [
    { "icon": "check", "text": "Everyone is available Saturday evening" },
    { "icon": "check", "text": "Fits all 5 members' budgets" },
    { "icon": "check", "text": "4 of 5 ranked it in their top two" }
  ],
  "rank": 1
}
```

---

## 5. Privacy Model (Budgets)

AgreeGo promises: *"the group only sees 'Fits everyone's budget', never 'Aman can only afford ₹500'."*
Firestore security rules work **per document**, so the schema enforces this structurally:

| Data | Where | Who can read |
|---|---|---|
| Individual `budget_max` constraint | `events/{id}/constraints` (`visibility: "private"`) | Owner (`userId`) + backend engine only |
| Aggregate budget fit | `scores/{ideaId}.breakdown.budgetFit` | All participants |
| Disqualification reason | `ideas.disqualifiedReason`, `scores.violatedHardCount` | All participants — **counts only, never names** |
| Event budget range | `events.budgetHint` | All participants (organizer's public guideline, not anyone's personal limit) |
| Per-member satisfaction | `scores.memberSatisfaction` | All participants (a satisfaction %, not a budget) |

> ⚠️ Raw chat imports may contain budgets; `chatImports.extracted.budgets` is readable by the uploader only and is moved into private `constraints` when the event is built. Raw chat text is purged (`rawTextDeleted`) after parsing.

---

## 6. Security Rules (Summary)

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {

    function signedIn()        { return request.auth != null; }
    function isSelf(uid)       { return signedIn() && request.auth.uid == uid; }
    function eventData(eid)    { return get(/databases/$(db)/documents/events/$(eid)).data; }
    function isParticipant(eid){ return signedIn() && request.auth.uid in eventData(eid).participantIds; }
    function isOrganizer(eid)  { return signedIn() && request.auth.uid == eventData(eid).organizerId; }

    match /users/{uid} {
      allow read, write: if isSelf(uid);
      match /{sub=**} { allow read, write: if isSelf(uid); }
    }

    match /groups/{gid} {
      allow read: if signedIn() && request.auth.uid in resource.data.memberIds;
      allow create: if signedIn();
      allow update, delete: if isSelf(resource.data.ownerId);
      match /members/{uid} {
        allow read: if signedIn() && request.auth.uid in get(/databases/$(db)/documents/groups/$(gid)).data.memberIds;
      }
    }

    match /events/{eid} {
      allow read: if isParticipant(eid);
      allow create: if signedIn();
      allow update: if isOrganizer(eid)
        && !request.resource.data.diff(resource.data).affectedKeys()
            .hasAny(['topIdeaId','topFitScore','isDeadlocked','recommendedPlanId','engineStatus','lastEngineRunAt']);

      match /constraints/{cid} {            // 🔒 private
        allow read:   if signedIn() && (resource.data.userId == request.auth.uid
                         || (resource.data.visibility == 'group' && isParticipant(eid)));
        allow create: if isParticipant(eid) && request.resource.data.userId == request.auth.uid;
        allow update, delete: if resource.data.userId == request.auth.uid;
      }

      match /ideas/{iid} {
        allow read: if isParticipant(eid);
        allow create: if isParticipant(eid) && request.resource.data.proposedBy == request.auth.uid;
        allow update, delete: if isOrganizer(eid) || resource.data.proposedBy == request.auth.uid;
      }

      match /availability/{uid} { allow read: if isParticipant(eid); allow write: if isSelf(uid) && isParticipant(eid); }
      match /votes/{uid}        { allow read: if isParticipant(eid); allow write: if isSelf(uid) && isParticipant(eid); }

      match /scores/{iid}       { allow read: if isParticipant(eid); allow write: if false; }  // engine only

      match /plans/{pid} {
        allow read: if isParticipant(eid);
        allow write: if false;                                                                 // via Cloud Function (lock plan)
        match /rsvps/{uid}    { allow read: if isParticipant(eid); allow write: if isSelf(uid) && isParticipant(eid); }
        match /payments/{uid} { allow read: if isSelf(uid) || isOrganizer(eid);
                                allow update: if isSelf(uid) || isOrganizer(eid); }
      }

      match /simulations/{sid}  { allow read, create: if isOrganizer(eid); allow update, delete: if false; }
    }

    match /invites/{code}       { allow get: if signedIn(); allow list: if false; allow write: if false; }
    match /chatImports/{id}     { allow read, create: if signedIn() && request.auth.uid == resource.data.uploadedBy; }
  }
}
```

> Joining via invite code, locking a plan, running the engine, and generating payment links are **Cloud Functions / Admin SDK** operations — they bypass client rules and keep counters (`memberCount`, `participantIds`, RSVP summaries) consistent.

---

## 7. Composite Indexes

| Collection | Fields | Purpose |
|---|---|---|
| `events` | `participantIds` (array-contains) + `status` (asc) + `updatedAt` (desc) | "My active events" dashboard |
| `events` | `groupId` (asc) + `createdAt` (desc) | Event history within a group |
| `groups` | `memberIds` (array-contains) + `updatedAt` (desc) | "My groups" list |
| `events/{id}/ideas` | `status` (asc) + `createdAt` (desc) | Active ideas list |
| `events/{id}/scores` | `isDisqualified` (asc) + `groupFitScore` (desc) | Leaderboard of valid options |
| `users/{uid}/notifications` | `isRead` (asc) + `createdAt` (desc) | Unread badge / feed |
| **Collection group** `payments` | `userId` (asc) + `status` (asc) | "What do I still owe?" across all events |
| **Collection group** `rsvps` | `userId` (asc) + `status` (asc) | "Events I've said Maybe to" |
| **Collection group** `members` | `uid` (asc) + `status` (asc) | Reverse lookup of a user's groups |

---

## 8. Cloud Functions That Own Derived Data

| Trigger | Writes | Purpose |
|---|---|---|
| `onCreate` constraint / `onWrite` availability / votes / ideas | `scores/*`, `events.top*`, `events.isDeadlocked` | Re-run the deterministic Decision Engine (debounced) |
| Callable `joinWithInvite(code)` | `groups.memberIds`, `members/*`, `events.participantIds`, `invites.useCount` | Safe invite redemption |
| Callable `parseConstraintText(text)` | `constraints/*` | LLM → structured constraints |
| Callable `importChat(importId)` | `chatImports.*`, `ideas/*`, `constraints/*`, `participants/*` | WhatsApp import pipeline |
| Callable `resolveDeadlock(eventId)` | `ideas/*` (`source: ai_compromise`), `scores/*` | Generative compromise |
| Callable `runWhatIf(eventId, overrides)` | `simulations/*` | What-If Simulator |
| Callable `lockPlan(planId)` | `plans.status`, `events.status/lockedPlanId`, `rsvps/*`, `payments/*` | Lock, seed RSVPs, create split |
| `onWrite` rsvp / payment | `plans.rsvpSummary`, `plans.paymentSummary`, `events.stats.*` | Keep counters in sync |
| Scheduled (hourly) | `notifications/*`, FCM push | RSVP + payment reminders, deadlines |

---

## 9. Plan Lifecycle ↔ Data

```
draft ──► voting ──► locked ──► completed
  │          │          │
  │          │          └─ plan.status = locked · rsvps + payments created
  │          └─ ideas, constraints, availability, votes → scores → plan (recommended)
  └─ event created (manual / one-sentence prompt / chat import)
```

| Event `status` | Active collections |
|---|---|
| `draft` | `participants`, `constraints`, `availability` |
| `voting` | + `ideas`, `votes`, `scores`, `plans` (recommended), `simulations` |
| `locked` | + `plans` (locked), `rsvps`, `payments` |
| `completed` | Read-only; payments may still be settling |
