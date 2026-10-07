# 🌐 Web Architecture & Implementation Prompt
### Event Co-Planning Platform (Next.js Web App)

> **How to use this document:** This is an implementation brief. Hand it (whole or section by section) to your AI coding assistant or teammates. It contains no code, only the structure, pages, behaviour and flow that the web app must follow. Build in the order given in Section 12.

---

## 1. Project Brief (Context for the Builder)

**Product:** A web app where a friend group proposes event ideas, shares constraints (time, budget, taste), and an AI Group Decision Engine recommends one plan. The group then confirms, splits the cost, and locks the plan.

**Core pipeline the UI must express:**
`Ideas → Preferences → Compare → Agreement → Commitment → Final Plan`

**Headline innovations the UI must showcase:**
1. Group Fit Score with a breakdown
2. "Why this plan?" explanation
3. Deadlock Resolver (AI-generated compromise)
4. One-sentence → complete plan
5. Natural-language constraint input
6. What-If Simulator
7. WhatsApp chat import
8. Privacy-aware budgets (individual budgets are never shown to others)

**Users:** Organizer (creates and locks) and Members (join via link, no heavy sign-up).

---

## 2. Tech Stack & Conventions

| Area | Decision |
|---|---|
| Framework | Next.js (App Router) with TypeScript |
| Styling | Tailwind CSS + a component library (shadcn/ui recommended) |
| State | Server state via React Query (TanStack Query); small UI state via local component state or Zustand |
| Forms | React Hook Form + Zod validation |
| Realtime | Backend realtime channel (e.g., Supabase Realtime or WebSocket) for live votes and plan updates |
| Charts / Visuals | A lightweight chart library for score bars, radar and what-if comparison |
| Animations | Framer Motion for score counters, plan reveal and list reordering |
| Auth | Lightweight: phone or email OTP / magic link; guest join via invite link with name only |
| API | Next.js route handlers acting as a thin layer over the backend and AI services |
| Responsiveness | Mobile-first (most friends will open invite links on phones) |
| Theme | Light and dark mode |

**Conventions**
- Route groups separate public, auth and app areas.
- Server Components for data-heavy pages, Client Components only for interactive parts.
- All AI calls go through server-side API routes (never from the browser).
- Every page has loading, empty and error states.
- Individual budgets and private constraints are never returned by any API to other members.

---

## 3. Directory Structure

```
web/
├── app/
│   ├── (marketing)/
│   │   ├── page.tsx                      → Landing page (with One-Sentence Planner)
│   │   ├── how-it-works/page.tsx
│   │   └── layout.tsx
│   │
│   ├── (auth)/
│   │   ├── login/page.tsx
│   │   ├── verify/page.tsx               → OTP / magic-link verification
│   │   └── layout.tsx
│   │
│   ├── join/
│   │   └── [inviteCode]/page.tsx         → Invite landing (guest or login join)
│   │
│   ├── (app)/
│   │   ├── layout.tsx                    → App shell (nav, user menu, notifications)
│   │   ├── dashboard/page.tsx            → All groups and events overview
│   │   ├── groups/
│   │   │   ├── new/page.tsx
│   │   │   └── [groupId]/
│   │   │       ├── page.tsx              → Group home
│   │   │       ├── members/page.tsx
│   │   │       └── settings/page.tsx
│   │   │
│   │   ├── events/
│   │   │   ├── new/page.tsx              → Create event (manual / AI prompt / WhatsApp import)
│   │   │   ├── import/page.tsx           → WhatsApp import wizard
│   │   │   └── [eventId]/
│   │   │       ├── layout.tsx            → Event workspace shell (header + stepper + tabs)
│   │   │       ├── page.tsx              → Overview (live status)
│   │   │       ├── preferences/page.tsx  → My constraints (natural language)
│   │   │       ├── ideas/page.tsx        → Propose and view ideas
│   │   │       ├── availability/page.tsx → Time slot grid
│   │   │       ├── vote/page.tsx         → Ranked voting
│   │   │       ├── plan/page.tsx         → AI recommendation, fit scores, why-this-plan
│   │   │       ├── simulator/page.tsx    → What-If Simulator
│   │   │       ├── deadlock/page.tsx     → Deadlock Resolver
│   │   │       ├── finalize/page.tsx     → RSVP and lock plan
│   │   │       └── payments/page.tsx     → Cost split and payment tracker
│   │   │
│   │   └── profile/page.tsx
│   │
│   ├── p/
│   │   └── [shareId]/page.tsx            → Public read-only final plan card
│   │
│   ├── api/
│   │   ├── auth/...
│   │   ├── groups/...
│   │   ├── events/...
│   │   ├── ideas/...
│   │   ├── votes/...
│   │   ├── constraints/...
│   │   ├── availability/...
│   │   ├── ai/
│   │   │   ├── parse-constraints/
│   │   │   ├── generate-plans/           → One-sentence → plans
│   │   │   ├── explain-plan/
│   │   │   ├── resolve-deadlock/
│   │   │   ├── simulate/
│   │   │   └── import-chat/
│   │   ├── plans/...
│   │   ├── rsvp/...
│   │   └── payments/...
│   │
│   ├── not-found.tsx
│   ├── error.tsx
│   ├── loading.tsx
│   └── globals.css
│
├── components/
│   ├── ui/                               → Base primitives (button, card, dialog, tabs, toast…)
│   ├── layout/                           → Navbar, Sidebar, MobileNav, EventStepper, PageHeader
│   ├── landing/                          → Hero, PromptBox, FeatureStrip, DemoPreview
│   ├── group/                            → GroupCard, MemberAvatarStack, InviteShare
│   ├── event/                            → EventCard, StatusBadge, ProgressTracker, ResponseMatrix
│   ├── preferences/                      → NaturalLanguageInput, ConstraintChips, PrivacyNote
│   ├── ideas/                            → IdeaCard, IdeaForm, AiSuggestPanel
│   ├── availability/                     → TimeGrid, OverlapHeatmap, SlotPicker
│   ├── voting/                           → RankList (drag to rank), VoteSummary
│   ├── plan/                             → PlanCard, FitScoreRing, ScoreBreakdownBars,
│   │                                       WhyThisPlan, MemberSatisfaction, RunnerUpList
│   ├── simulator/                        → WhatIfControls, ComparisonBars, DeltaBadge
│   ├── deadlock/                         → TieBanner, CompromiseCard
│   ├── import/                           → FileDropzone, ParsePreview, ExtractedItemsTable
│   ├── finalize/                         → RsvpPanel, LockPlanDialog, ShareCard
│   └── payments/                         → SplitCalculator, PayerList, UpiPayButton
│
├── lib/
│   ├── api-client/                       → Typed wrappers around API routes
│   ├── hooks/                            → useEvent, useVotes, usePlan, useRealtime, useSimulator
│   ├── validators/                       → Zod schemas
│   ├── utils/                            → Formatting (₹, dates), share link helpers
│   ├── constants/                        → Categories, status enums, score weights labels
│   └── auth/                             → Session helpers, guest identity
│
├── types/                                → Shared TypeScript types (Event, Idea, Plan, Constraint…)
├── store/                                → Minimal global UI state
├── public/                               → Logos, illustrations, OG images
├── styles/                               → Design tokens
├── middleware.ts                         → Route protection and invite handling
└── config/                               → Env and feature flags
```

---

## 4. Global App Shell

**Public layout:** Slim top bar (logo, How it works, Login / Get Started). Footer.

**App layout (authenticated):**
- Left sidebar on desktop (Dashboard, Groups, Profile); bottom tab bar on mobile
- Top bar with notification bell and user menu
- Toast area for realtime updates (e.g., "Riya just voted")

**Event workspace layout (inside an event):**
- Header with event name, group avatars and status badge
- **Stepper** showing the pipeline: Preferences → Ideas → Availability → Vote → AI Plan → Finalize → Pay
- Tab navigation matching the stepper, with completion ticks per step
- A persistent **"Current Decision" strip** at the top that always shows the live leading plan or "Waiting on 2 people". This is the single source of truth that removes "so what's the plan?" messages.

---

## 5. Pages: Structure & Behaviour

Each page lists its purpose, layout sections, key interactions, and states.

---

### 5.1 Landing Page `/`
**Purpose:** Hook judges and users in 10 seconds; let them try the AI immediately.

**Sections (top to bottom)**
1. **Hero:** headline, subtext, primary CTA "Plan an event" and secondary CTA "Import WhatsApp chat"
2. **Prompt Box (centrepiece):** large input with placeholder "What does your group feel like doing?" plus 3 clickable example prompts
3. **Instant Result Preview:** after submit, show 3 plan cards (Plan A/B/C) with fit score, cost range, travel time. Locked actions prompt login only when the user tries to vote or lock.
4. **Problem → Solution strip:** chaotic chat on the left, clean plan card on the right
5. **Feature highlights:** Group Fit Score, Why this plan, Deadlock Resolver, What-If, WhatsApp import
6. **How it works:** 4 steps
7. **Final CTA + footer**

**Interactions:** Prompt submit calls the plan generation API; results animate in. Guest can explore results without signing up.
**States:** Loading skeleton for the plan cards; friendly error if AI fails; validation if the prompt is too short.

---

### 5.2 How It Works `/how-it-works`
Short explainer with the pipeline diagram, a mini interactive demo of fit score changing, and CTA.

---

### 5.3 Login `/login` and Verify `/verify`
**Purpose:** Frictionless auth.
**Structure:** Single card with phone or email input → OTP / magic-link verification screen → redirect to the original destination (invite or dashboard).
**Rules:** Preserve the `redirect` target; first-time users are asked for a display name and avatar colour.

---

### 5.4 Invite Landing `/join/[inviteCode]`
**Purpose:** The most important entry point for friends; it must take under 15 seconds.
**Structure**
1. Group and event preview card (event name, organizer, member avatars, deadline)
2. Name input (guest join) or "Continue with login"
3. Join button
**After joining:** Redirect straight to the event's **Preferences** step with a short welcome tooltip.
**States:** Invalid or expired code; event already locked (show the final plan read-only).

---

### 5.5 Dashboard `/dashboard`
**Purpose:** Overview of everything the user is part of.
**Sections**
1. **Needs your attention:** events waiting on this user's response (vote, availability, RSVP, payment)
2. **Active events:** cards with status badge, progress ring (e.g., "4/6 responded") and current leading plan
3. **Upcoming locked plans:** date, venue, cost, payment status
4. **My groups:** group cards with avatar stacks
5. **Quick actions:** New event, New group, Import chat
**States:** Empty state with illustration and "Plan your first outing".

---

### 5.6 Create Group `/groups/new`
Group name, optional emoji/cover, invite members (shareable link, QR code, copy-for-WhatsApp message). Creates the group and routes to Group Home.

### 5.7 Group Home `/groups/[groupId]`
- Group header with members and invite share
- Tabs or sections: Active events, Past events, Members
- CTA "Plan a new event" (preselects this group)

### 5.8 Group Members `/groups/[groupId]/members`
List of members with roles; organizer can remove members or regenerate the invite link.

### 5.9 Group Settings `/groups/[groupId]/settings`
Rename, change cover, leave or delete group, notification defaults.

---

### 5.10 Create Event `/events/new`
**Purpose:** Three ways to start, presented as three clear choices.

| Mode | What the user does |
|---|---|
| **✨ Describe it** | Type one sentence; AI pre-fills date range, budget, group size and candidate ideas |
| **📝 Manual** | Form: event title, group, date range, rough budget, response deadline |
| **💬 Import WhatsApp chat** | Go to the import wizard (5.11) |

**Review step:** Show what the AI understood (as editable chips) before creating. Creating the event generates the invite link and routes to the event overview.

---

### 5.11 WhatsApp Import Wizard `/events/import`
**Purpose:** Turn a raw exported chat into a structured event. A 4-step wizard.

1. **Upload:** Dropzone for the exported chat file, with a short "how to export" helper (collapsible instructions for Android and iOS) and a privacy note stating that the file is processed only to extract planning information.
2. **Processing:** Animated progress with stage labels (Reading messages → Finding ideas → Detecting availability → Detecting budgets).
3. **Review extraction:** Editable table grouped into: *Proposed ideas*, *Availability hints per person*, *Budget mentions*, *Preferences and objections*, *People who haven't responded*. Each row shows the original message snippet as evidence, plus confirm / edit / delete controls. Unmatched participants can be mapped to group members.
4. **Create:** Event is created pre-populated; the user is sent to the AI Plan page to see the first recommendation immediately.

**States:** Unsupported file, very large file, no useful info found (offer manual mode).

---

### 5.12 Event Overview `/events/[eventId]`
**Purpose:** The live command centre.
**Sections**
1. **Current Decision card:** leading plan with fit score, or "Waiting for 2 people"
2. **Response Matrix:** members × steps (Preferences, Availability, Vote, RSVP) with ticks; nudge button for organizer to remind pending members
3. **Timeline of activity:** "Aman added Go-karting", "Riya set availability"
4. **Invite panel:** link, QR, WhatsApp share text
5. **Next action button:** context-aware (e.g., "Add your availability", "Run AI Plan", "Lock plan")
**Realtime:** Matrix and activity update live.

---

### 5.13 My Preferences `/events/[eventId]/preferences`
**Purpose:** Capture constraints with zero form fatigue.
**Structure**
1. **Natural-language box:** "Tell us anything: when you're free, budget, what you'd love or hate"
2. **AI-understood chips:** below the box, extracted constraints appear as editable chips (Time ≥ 6 PM, Budget ≤ ₹800, Outdoor ❌, Adventure +++). Each chip can be corrected, deleted or toggled between *hard* and *soft*.
3. **Quick-add helpers (optional):** budget slider, dietary toggles, travel tolerance
4. **Privacy note:** a clear banner stating "Your budget is private. The group only sees whether a plan fits everyone."
**States:** Parsing indicator; if parsing fails, fall back to manual helpers.

---

### 5.14 Ideas `/events/[eventId]/ideas`
**Purpose:** Collect candidate activities.
**Sections**
1. **Add idea form:** title, category, optional venue, estimated cost per person, duration
2. **AI Suggest panel:** "Suggest ideas based on our group" returns clickable cards that can be added in one tap
3. **Idea grid:** IdeaCard with proposer, cost, category tag and a quick interest reaction
**Rules:** Organizer can merge duplicates and remove ideas; minimum two ideas required before voting opens.

---

### 5.15 Availability `/events/[eventId]/availability`
**Purpose:** Find overlapping time.
**Structure**
1. **Time grid:** days as columns and slots as rows; tap or drag to mark free, with a "Mostly free / Only if needed" second state
2. **Overlap heatmap:** a toggle that switches from "my view" to the group heat view showing how many can attend each slot (no names shown for private entries)
3. **Best slots summary:** top three slots with attendee counts
**Rules:** Mobile-friendly tap interaction; editable until the deadline.

---

### 5.16 Vote `/events/[eventId]/vote`
**Purpose:** Capture ranked preference, not just yes/no.
**Structure**
1. **Drag-to-rank list** of ideas (top choice first), with an option to mark "Would not attend"
2. **Live vote summary:** distribution and number of voters so far (no individual rankings visible)
3. **Tie detector banner:** if a tie or near-tie appears, a banner suggests opening the Deadlock Resolver
**States:** Voting closed; waiting for others; changed vote confirmation.

---

### 5.17 AI Plan `/events/[eventId]/plan` ⭐ (Hero page)
**Purpose:** Show the engine's recommendation and make it feel intelligent and trustworthy.
**Sections (in order)**
1. **Recommended Plan card:** plan title, day and time, cost per person, travel estimate, "5/5 can attend", and the large **Group Fit Score ring**
2. **Score breakdown:** horizontal bars for Availability, Budget fit, Preference, Travel, Group fairness
3. **Why this plan?:** checklist of reasons in plain language (everyone available, fits all budgets, 4/5 ranked it top two, travel under 25 min, no dietary conflicts)
4. **Per-member satisfaction:** small bars or avatars with satisfaction percentage; hovering shows what each person gave up (without exposing private numbers)
5. **Runner-up plans:** Plan B and Plan C as compact cards with "Compare" action
6. **Action bar:** *Run What-If*, *Open Deadlock Resolver*, *Re-run with latest responses*, *Lock this plan* (organizer only)
**Interactions:** Re-run shows an animated score change; clicking a runner-up swaps the hero card with a smooth transition.
**States:** Not enough responses yet (show who's missing and a "Run with current data" option); AI error with retry.

---

### 5.18 What-If Simulator `/events/[eventId]/simulator`
**Purpose:** Interactive, judge-friendly exploration.
**Structure**
1. **Control panel:** budget cap slider, "mark member unavailable on day X" selector, dropdown to change day or time window, toggle to exclude a category, a free-text "What if…?" box
2. **Live comparison:** side-by-side bars of current vs simulated fit scores for each plan with up/down delta badges
3. **New recommendation banner:** "Recommendation changes to Sunday Movie (96%)" when applicable
4. **Apply or Reset:** organizer can adopt the scenario (which updates the real constraints) or reset it
**Rules:** Simulations never change real data until applied.

---

### 5.19 Deadlock Resolver `/events/[eventId]/deadlock`
**Purpose:** Break ties creatively.
**Structure**
1. **Tie banner:** shows the competing options and vote split
2. **"Find a compromise" button** with a short thinking animation
3. **Compromise cards:** e.g., Movie + Dinner with time, cost per person, and per-member satisfaction bars. Label them "New — nobody proposed this".
4. **Explain:** short reasoning on why this compromise works
5. **Actions:** Put to a quick group vote, or Adopt as the plan (organizer)

---

### 5.20 Finalize `/events/[eventId]/finalize`
**Purpose:** Convert agreement into commitment.
**Structure**
1. **Proposed final plan summary** with all five answers (What, When, Where, How much, Who)
2. **RSVP panel:** In / Maybe / Out for every member with live status, plus a deadline countdown
3. **Lock Plan dialog (organizer):** confirmation showing the impact ("6 people will be notified, payment requests will be created")
4. **After locking:** confetti-style success, shareable plan card, "Add to calendar" buttons and a "Copy WhatsApp message" button
**Rules:** Locking is blocked if fewer than the minimum attendees are confirmed (organizer can override with a warning).

---

### 5.21 Payments `/events/[eventId]/payments`
**Purpose:** Split costs and track who has paid.
**Structure**
1. **Cost breakdown:** line items (tickets, food, etc.) with an equal or custom split toggle
2. **Per-person amounts** with the payment status chip (Pending / Paid / Overdue)
3. **Pay action for the member:** UPI pay button that opens a UPI app, plus "Mark as paid" for manual confirmation
4. **Organizer view:** payment tracker with remind-all and remind-one actions
**States:** Event not locked (payments disabled); everyone paid (success state).

---

### 5.22 Public Plan Card `/p/[shareId]`
Read-only shareable page with event title, time, place, cost per head, attendee avatars and a join/RSVP button. Optimised with an OG image for rich previews when shared on WhatsApp.

---

### 5.23 Profile `/profile`
Display name, avatar, notification preferences, UPI ID (optional), sign out.

---

### 5.24 System Pages
`not-found` (friendly 404 with CTA to dashboard), `error` (retry), global `loading` skeletons.

---

## 6. Web App Flows

### 6.1 Organizer Flow (Happy Path)

```
Landing → Login → Dashboard → Create Event (Describe it / Manual / Import)
   → Event Overview → Share invite link on WhatsApp
   → Add own Preferences → Add Ideas → Add Availability
   → Wait / Nudge pending members (Overview)
   → AI Plan → (optional) What-If Simulator → (if tie) Deadlock Resolver
   → Finalize → Lock Plan → Share Plan Card
   → Payments → Track until all paid
```

### 6.2 Member Flow (Invite Path)

```
Invite link → Join page (enter name) → Preferences (natural language)
   → Ideas (add / react) → Availability → Vote (rank)
   → Notification: "Plan recommended" → View AI Plan
   → RSVP → Pay via UPI → See locked Public Plan Card
```

### 6.3 WhatsApp Import Flow

```
Dashboard / New Event → Import Chat → Upload file
   → Processing → Review extracted items (edit / confirm)
   → Event created → AI Plan page with first recommendation
   → Invite pending members → continue with the Organizer Flow
```

### 6.4 One-Sentence Flow (Demo Fast-Path)

```
Landing prompt → 3 instant plan cards (guest) → Click "Lock this plan" or "Vote"
   → Login / create group → Event created with the chosen plan as a candidate
   → Invite friends
```

### 6.5 Deadlock & What-If Loop

```
Vote results tie → Tie banner → Deadlock Resolver → Compromise cards
   → Quick group vote on compromise → Plan updated
   OR
AI Plan → Open Simulator → Change constraint → See deltas
   → Apply to real data → Re-run plan
```

### 6.6 Event Status Lifecycle

```
Draft → Collecting (preferences / ideas / availability) → Voting
   → Recommended → Finalizing (RSVP) → Locked → Payments → Completed
   (any state → Cancelled by organizer)
```

### 6.7 Navigation Map

```
/ ─┬─ /how-it-works
   ├─ /login → /verify
   ├─ /join/[code] ─────────────┐
   └─ /p/[shareId]              │
                                ▼
/dashboard ─┬─ /groups/new, /groups/[id], /members, /settings
            ├─ /events/new, /events/import
            └─ /events/[id] ─ preferences · ideas · availability · vote
                              · plan · simulator · deadlock
                              · finalize · payments
/profile
```

---

## 7. API Surface (Endpoint Names Only)

| Domain | Endpoints (purpose) |
|---|---|
| Auth | request OTP, verify OTP, guest join, session |
| Groups | create, get, list mine, update, regenerate invite, remove member |
| Events | create, get, list, update status, cancel |
| Constraints | save raw text (returns parsed constraints), update chip, delete |
| Ideas | create, list, update, merge, delete, AI suggest |
| Availability | save slots, get overlap heatmap |
| Votes | submit ranking, get summary |
| AI | parse constraints, generate plans from sentence, explain plan, resolve deadlock, simulate scenario, import chat |
| Plans | compute plan, get plan, adopt compromise, lock plan |
| RSVP | set status, get list |
| Payments | create split, update status, remind |
| Share | get public plan by shareId |

**Privacy rule for APIs:** responses to members must expose only aggregated or boolean results for budgets and private constraints (e.g., "fits everyone: yes").

---

## 8. Data & State Handling

- **Server state:** events, ideas, votes, plans fetched with React Query; invalidate on realtime events.
- **Realtime subscriptions:** event activity, response matrix, vote counts, plan updates, RSVP changes and payment status.
- **Optimistic updates:** votes, RSVPs and idea reactions feel instant.
- **Draft persistence:** preference text and availability drafts are saved so a refresh never loses input.
- **Guest identity:** stored locally with a token so a returning guest keeps their responses.

---

## 9. UX & Design Guidelines

- **Mobile first:** invite links will be opened on phones; thumb-friendly controls and bottom sheets.
- **Visual language:** friendly, modern, social. Rounded cards, avatar stacks, subtle gradients; score visuals use a consistent colour scale (green high, amber medium, red low).
- **Show the AI working:** short staged loaders ("Reading preferences → Comparing options → Balancing fairness").
- **Explainability everywhere:** every score has a "why" affordance.
- **Progress clarity:** the stepper and "Current Decision" strip are always visible inside an event.
- **Accessibility:** keyboard navigation, sufficient contrast, labels on score visuals, reduced-motion support.
- **Microcopy:** casual and clear ("Waiting on Riya and Aman").

---

## 10. Non-Functional Requirements

| Area | Requirement |
|---|---|
| Performance | Landing page LCP under 2.5s; AI actions show progress feedback |
| Security | Server-side AI keys, rate limiting on AI and OTP routes, input sanitisation |
| Privacy | Chat files are processed only for extraction and deleted after; private budgets never leave the server |
| Reliability | Graceful fallbacks if the AI is slow or fails (manual entry paths) |
| SEO / Sharing | OG metadata for the landing page and public plan cards |
| Analytics | Track funnel: prompt → plan → invite → lock → paid |

---

## 11. Demo-Critical Checklist

These pages and interactions must be flawless for the hackathon demo:

- [ ] Landing prompt box returning three plan cards quickly
- [ ] WhatsApp import wizard with a believable pre-loaded sample chat
- [ ] AI Plan page with animated Group Fit Score and Why this plan
- [ ] Deadlock Resolver producing a visible compromise card
- [ ] What-If Simulator with live delta badges
- [ ] Lock Plan → shareable card → payment split
- [ ] A seeded demo group so the demo works even with poor connectivity

---

## 12. Recommended Build Order

1. **Foundation:** project setup, design tokens, base UI components, app shell, auth, route protection
2. **Groups and invites:** create group, invite link, join page, dashboard shell
3. **Event workspace skeleton:** layout, stepper, Current Decision strip, overview, response matrix
4. **Input steps:** preferences (with parsing), ideas, availability, vote
5. **Decision engine UI:** AI Plan page (fit ring, breakdown, why, satisfaction, runner-ups)
6. **Innovation pages:** Deadlock Resolver, What-If Simulator
7. **Landing page prompt flow:** one-sentence to plans
8. **WhatsApp import wizard**
9. **Finalize, RSVP and lock**, then Payments and the public plan card
10. **Realtime, notifications, polish:** loading, empty and error states, animations, responsive checks
11. **Demo seeding and rehearsal**

---

## 13. Instructions to the Implementer (Prompt Summary)

> Build the web app using the directory structure in Section 3. Implement each page exactly with the sections, interactions and states defined in Section 5, and wire them together using the flows in Section 6. Keep individual budgets private at all times. Make the AI Plan page the visual centrepiece, and make every score explainable. Prioritise a mobile-first, fast, friendly experience, and follow the build order in Section 12. Ask for clarification only when a requirement conflicts with this document.
