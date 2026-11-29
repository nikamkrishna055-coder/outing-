# 🎨 AgreeGo — Mobile UI Design Spec (Screen by Screen)

*Companion to `AgreeGo_Mobile_Architecture.md`. Visual language is taken **as-is** from the reference mock (warm cream background, orange pill buttons, lavender/violet accents, big rounded cards, circular category chips, bottom bar with centre "+" button). Screens, routes and content follow the architecture file (Part 9).*

> **How to use**
> Paste this file into Cursor / Windsurf / Copilot together with the architecture file. Architecture = *what & how it works*. This file = *how it looks & exact text*. Build `core/theme` from Section 2 first, then `shared/widgets` from Section 4, then screens from Section 5 onward.

---

## 1. Reference → AgreeGo Mapping

| Reference screen | Becomes in AgreeGo | Route |
|---|---|---|
| Welcome ("Find Your Perfect Furry Companion") | Welcome / Onboarding hero | `/onboarding` |
| Home ("Find a furry friend") | Home dashboard | `/home` |
| Pet detail ("Buddy") | Event Hub + Recommendation + Final Plan (same layout) | `/events/:eventId` |
| Orange "Adopt Buddy" button | State-dependent primary action ("Lock this plan" etc.) | — |
| Heart / share icons on hero | Share + overflow icons | — |
| Category circles (All Pets, Dogs, Cats…) | Idea categories (All, Food, Movie, Sports…) | — |
| Pet cards (Buddy, Luna) | Event cards with Fit Score | — |
| Chat circle next to CTA | Group chat / nudge shortcut | — |

---

## 2. Design Tokens (copy exactly)

### 2.1 Colours — Light theme (default, matches reference)

| Token | Hex | Where it is used (from reference) |
|---|---|---|
| `background` | `#FFF8F0` | Screen background (soft cream) |
| `surface` | `#FFFFFF` | Cards, search bar, bottom bar |
| `surfaceWarm` | `#FFF3E6` | Feature rows, info chips |
| `primary` (Orange) | `#F7882F` | Main buttons ("Get Started"), highlighted headline word, active nav tab, "Login", "See all"-style links |
| `primaryDark` | `#E97512` | Pressed state of orange |
| `primarySoft` | `#FDE3C8` | Peach banner card ("Join Our Animal Lover Community") |
| `accent` (Violet) | `#6C4FD1` | Selected category ring, icons inside info chips, small badges |
| `accentSoft` | `#E9E3F7` | Lavender hero / blob / card header areas |
| `accentChip` | `#EFEAFB` | Pill badge ("2 Years Old") |
| `pinkSoft` | `#FBE3E6` | Second card header tint |
| `heart` | `#E8484F` | Favourite / like icon |
| `textPrimary` | `#1E1B2E` | Headlines, card titles |
| `textSecondary` | `#6F6C7A` | Subtitles, descriptions, helper text |
| `textOnPrimary` | `#FFFFFF` | Text on orange buttons |
| `divider` | `#EFE6DA` | Thin separators |
| `success` | `#2FA66A` | "In", paid, fits budget |
| `warning` | `#F5A623` | "Maybe", pending |
| `danger` | `#E5484D` | "Out", conflicts |

**Score gradient (fit score 0–100):** `#E5484D` → `#F5A623` → `#2FA66A`.

### 2.2 Colours — Dark theme

| Token | Hex |
|---|---|
| `background` | `#15121F` |
| `surface` | `#201C2E` |
| `surfaceWarm` | `#2A2438` |
| `primary` | `#FF9A47` |
| `accent` | `#9A82F0` |
| `accentSoft` | `#2F2750` |
| `primarySoft` | `#4A3320` |
| `textPrimary` | `#F4F1FA` |
| `textSecondary` | `#A9A4B8` |

### 2.3 Typography

| Role | Font | Size / Weight |
|---|---|---|
| Display (welcome headline) | Nunito | 34 / ExtraBold (800), line-height 1.15 |
| Headline (screen titles) | Nunito | 22 / Bold (700) |
| Title (card titles) | Nunito | 17 / Bold (700) |
| Body | Nunito Sans | 14 / Regular (400) |
| Label (buttons, chips) | Nunito | 14 / SemiBold (600) |
| Caption | Nunito Sans | 12 / Regular (400) |

Numbers (scores, ₹ amounts) use tabular figures.

### 2.4 Shape, spacing, elevation

| Item | Value |
|---|---|
| Spacing scale | 4, 8, 12, 16, 24, 32 |
| Screen side padding | 20 |
| Radius small / medium / large | 12 / 20 / 28 |
| Buttons | Full pill (radius 999), height 56 |
| Chips | Pill |
| Phone-style cards | Radius 24, soft shadow `0 6 20 rgba(120, 90, 40, 0.08)` |
| Min touch target | 48 dp |
| Motion | 150 ms taps, 300 ms transitions, 600 ms+ only for score reveal / lock celebration |

### 2.5 Iconography
Rounded outline icons (Material Rounded / Phosphor Regular). Active icon = filled + `primary`. Inactive = outline + `textSecondary`.

---

## 3. App Shell

### 3.1 Status / App bar
- Transparent background on hero screens; `background` colour elsewhere.
- Back button: **white circle, 40 dp, soft shadow**, chevron-left icon inside (as on the detail screen).
- Title left-aligned, Headline style.

### 3.2 Bottom Navigation (as in reference)
White rounded bar, soft top shadow, 5 slots:

| Slot | Label | Icon | Notes |
|---|---|---|---|
| 1 | **Home** | home | Active = orange |
| 2 | **Groups** | people | |
| 3 | *(no label)* | **+** | Centre **orange circle FAB (56 dp)** raised slightly above bar → opens "Plan something" sheet |
| 4 | **Activity** | bell / chat bubble | Unread dot in `heart` colour |
| 5 | **Profile** | person | |

**"Plan something" sheet** (opens from "+"): three tiles — "Plan with one sentence", "Create an event", "Import WhatsApp chat".

---

## 4. Shared Components (visual spec)

| Component | Look |
|---|---|
| **Primary button** | Orange pill, white bold label, optional trailing arrow icon (→) at far right inside button; 56 dp tall; full width. Loading = white spinner replaces label |
| **Secondary button** | White pill, 1.5 px orange border, orange label |
| **Text button** | Orange label, no background (e.g. "Login", "Skip", "Not now") |
| **Circular icon button** | 48 dp white circle, soft shadow (chat, share, back) |
| **Category chip (circle)** | 52 dp white circle with emoji/icon, label below (13 sp). **Selected:** violet 2 px ring + violet label |
| **Status chip** | Pill: Draft = grey, Collecting = amber, Voting = violet, Locked = green, Completed = grey-blue |
| **RSVP chip** | In = green, Maybe = amber, Out = red (soft tint backgrounds, strong text) |
| **Info chip** | `surfaceWarm` rounded rect, violet icon + dark label (e.g. "Male", "25 kg", "Vaccinated" style) |
| **Badge pill** | `accentChip` background, violet text (e.g. "2 days left") |
| **Section header** | Bold title left, orange "See all" right |
| **Event card** | White card radius 24; **top half tinted** (lavender or pink) with centered illustration/emoji, heart/favourite button top-right in white circle; below: title (bold), subtitle (grey), small row "date • members", location row with violet pin icon |
| **Group card** | White card, emoji avatar in `accentSoft` circle, name, "N members", active-event badge |
| **Idea card** | White card, category icon in tinted circle, title, cost "₹800 / person", place, drag handle (voting) |
| **Score ring** | Circular progress, gradient stroke, big number centre, label "Group Fit" |
| **Score bar row** | Label left, % right, rounded 8 px bar in score gradient |
| **Search bar** | White pill, search icon left, grey placeholder, **violet filter button** in white circle at right |
| **Avatar stack** | Overlapping 28 dp circles with white 2 px border, "+N" overflow |
| **Empty state** | Soft lavender blob illustration, message, one orange CTA |
| **Error state** | Message + secondary "Retry" button |
| **Offline banner** | Slim amber strip under app bar: "You're offline — showing saved data" |
| **Skeleton loader** | Shimmer on `surfaceWarm` rounded shapes |
| **Decorative extras** | Faint violet paw/shape watermarks in hero backgrounds → use faint **location-pin / sparkle** shapes in AgreeGo |

---

## 5. Screens

> Format per screen: **Background → Layout (top to bottom) → Exact text → Actions → States.**
> All colours/styles come from tokens above. All text must go through localization files.

---

### 5.1 Splash — `/splash`
- **Background:** `background` (cream) with faint lavender blob bottom-left.
- **Layout:** Centered logo (orange rounded square with white handshake/pin mark), app name "AgreeGo" in Display style, tagline below.
- **Text:** `AgreeGo` / **"From group-chat chaos to a locked plan"**
- **States:** Loading only; failure → "Something went wrong" + "Retry".

### 5.2 Welcome / Onboarding — `/onboarding`
*(Direct match of reference screen 1)*
- **Background:** Cream. Small violet outline heart/spark icon top-left. Faint decorative shapes.
- **Layout:**
  1. Headline (Display, left-aligned, 3 lines) with **one word in orange**
  2. Subtitle (grey, 2 lines)
  3. Large illustration card: lavender blob with friends hugging / group illustration, small orange heart bubble top-right
  4. White rounded **3-column feature row** with dividers
  5. Orange pill "Get Started →"
  6. Footer line with orange "Login"
- **Exact text:**
  - Headline: **"Plan Together. / Agree Faster. / **Go Now**"** (orange word = **"Faster."**)
  - Subtitle: "Turn messy group chats into one agreed, costed plan everyone loves."
  - Feature 1: icon (violet circle) **Propose** — "Share ideas"
  - Feature 2: icon (orange circle) **Agree** — "With AI"
  - Feature 3: icon (violet circle) **Go** — "Lock & split"
  - Button: **"Get Started"**
  - Footer: "Already have an account? **Login**"
- **3-slide carousel variant (arch §9.2):** page dots + "Skip" top-right:
  1. "Share ideas without chat chaos"
  2. "AI finds the plan that works for everyone"
  3. "Lock it, split it, go" — last slide button **"Get started"**
- **Actions:** Get Started → `/auth/phone`; Login → `/auth/phone`; Skip.

### 5.3 Phone Entry — `/auth/phone`
- **Layout:** Back circle button → Headline → helper → phone row (white pill: country code selector `🇮🇳 +91` | number input) → orange button → terms.
- **Text:** **"What's your number?"** / "We'll send you a 6-digit code to verify." / Button **"Send OTP"** / "By continuing you agree to our **Terms** and **Privacy Policy**"
- **States:** Button disabled (30 % opacity) until 10 digits; sending = loading button; errors "Enter a valid 10-digit number", "Too many requests, try again later".

### 5.4 OTP Verification — `/auth/otp`
- **Layout:** Title → masked number + orange "Edit" → six rounded white boxes (violet border on focus) → resend countdown → button.
- **Text:** **"Verify your number"** / "Code sent to +91 98•••••210" / **Edit** / "Resend code in 0:30" → "**Resend OTP**" / Button **"Verify"**
- **States:** wrong code = boxes shake + red text "Incorrect code. Try again."; "Code expired"; "Too many attempts".

### 5.5 Profile Setup — `/auth/profile-setup`
- **Layout:** Title → large circular avatar (lavender, initials, small orange camera badge) → "Name" field → "Preferred UPI ID (optional)" field → button.
- **Text:** **"Set up your profile"** / Name placeholder "Your name" / UPI placeholder "name@upi" / helper "Used only to make paying friends easier. You can change it later." / Button **"Continue"**
- **Avatar sheet options:** "Take photo", "Choose from gallery", "Use initials".

### 5.6 Home — `/home` (Tab 1)
*(Direct match of reference screen 2)*
- **Background:** Cream.
- **Layout (top to bottom):**
  1. **Header row:** hamburger/menu icon (white circle) · greeting block · notification bell in white circle with red unread dot
  2. **Search bar** (white pill) with violet filter button
  3. **Section header** "Categories" + "See all"
  4. **Category circles** row (scrollable)
  5. **Peach banner card** (`primarySoft`): title, orange "Join Now"-style button, small grey count, illustration at right
  6. **Needs your action** — horizontal cards
  7. **Section header** "Active events" + "See all" → **2-column event cards** (tinted tops: lavender, pink)
  8. **Recent plans** compact list
  9. Bottom navigation (Home active)
- **Exact text:**
  - Greeting small: "Hello, Krish! 👋"  *(use the user's first name)*
  - Greeting title: **"What's the plan today?"**
  - Search placeholder: "Search events, groups, ideas…"
  - Categories: **All Plans · Food · Movies · Sports · Trips · Others** *(idea categories: Food, Movie, Sports, Adventure, Trip, Music, Games, Other)*
  - Banner (quick planner): title **"Plan with one sentence"**, subtitle "What does your group feel like doing?", button **"Plan it"**, tiny label "AI-powered"
  - Section: **"Needs your action"** — card shows event title, missing step ("Add your constraints", "Vote now", "RSVP", "Pay ₹800") + orange mini button
  - Section: **"Active events"** — card: top tint + emoji, **title** ("Saturday Bowling"), grey subtitle ("Friends Gang"), row "Sat • 5 members", status chip, violet **Fit Score** "92%"
  - Section: **"Recent plans"**
- **Empty state:** lavender illustration, **"No plans yet"**, buttons **"Create a group"** (orange) and **"Plan with one sentence"** (outlined)
- **Actions:** Plan it → `/events/quick-plan`; card → relevant route; pull-to-refresh; centre "+" FAB.

### 5.7 Groups List — `/groups` (Tab 2)
- **Layout:** Title "Groups" + QR icon (white circle) → search pill → group cards list → bottom nav (Groups active).
- **Text:** Title **"Your groups"** / search "Search groups…" / card: emoji, name, "6 members", badge "1 active event" / "Last activity 2h ago" / FAB label **"New group"** (orange) / QR icon tooltip "Join with code or QR"
- **Empty:** **"No groups yet"** + buttons **"Create group"**, **"Join with code"**

### 5.8 Create Group — `/groups/create`
- **Layout:** Back circle + title → emoji/cover picker (large lavender circle with "+" ) → Name field → Description field → orange button.
- **Text:** **"Create a group"** / "Group name" / "Description (optional)" / Button **"Create group"**
- **Validation:** "Name must be 2–40 characters".
- **After success:** → Invite Sharing + snackbar "Group created 🎉".

### 5.9 Invite Sharing — `/groups/:groupId/invite`
- **Layout:** Group name header → **large white QR card** (violet QR, rounded 28) → link row with orange "Copy" → orange full-width **"Share on WhatsApp"** → outlined **"More options"** → joined counter.
- **Text:** "Invite friends to **Friends Gang**" / "Scan or share the link" / link `agreego.app/join/ABC123` / **Copy** / **"Share on WhatsApp"** / **"More options"** / "3 friends joined" / organizer text-button "Regenerate link" (confirm dialog: "Old link will stop working. Continue?")

### 5.10 Join Group & QR Scanner — `/groups/join/:code`, `/groups/scan`
- **Join landing:** lavender hero with group emoji (large), group name, avatar stack, active event chip; white bottom sheet with buttons.
  - Text: **"You're invited to"** / group name / "6 members" / "Active event: Saturday Bowling" / **"Join group"** (orange) / **"Not now"** (text)
  - States: "This invite link is invalid or expired", "You're already a member", "This group is full"
- **Scanner:** full-screen camera, rounded white scan frame with orange corners, torch toggle (white circle), bottom text link.
  - Text: "Point your camera at the QR code" / **"Enter code manually"**

### 5.11 Group Detail — `/groups/:groupId`
- **Layout:** Lavender header with back + overflow (⋮: Invite, Members, Leave group) → emoji + group name + avatar stack → **large Active-event card** (white, with 5-dot progress What/When/Where/How much/Who) → two buttons side by side → "Past events" → "Members" preview.
- **Text:** Active card: title, status chip, "3 of 5 decided", orange **"Open event"**; buttons **"New event"** (orange) · **"Import WhatsApp chat"** (outlined); sections **"Past events"**, **"Members"** + "See all"
- **Empty:** **"No events yet — start one"** + **"New event"**

### 5.12 Member Management — `/groups/:groupId/members`
- **Layout:** Title "Members" + orange "Invite" text button → list: avatar, name, role badge (Organizer = violet pill, Member = grey pill) → organizer swipe/menu: "Make organizer", "Remove".
- **Dialogs:** "Remove Riya from the group?" / "Transfer organizer role before leaving."

### 5.13 Create Event — `/events/create`
- **Layout:** Title → fields stacked (white rounded inputs, 56 dp): Event title, Group selector (dropdown), Date range (two pickers), Headcount stepper, Voting deadline, RSVP deadline → toggle row → orange button.
- **Text:** **"Plan an event"** / "Event title" / "Group" / "Rough dates (optional)" / "Expected headcount" / "Voting deadline" / "RSVP deadline" / toggle **"Let AI suggest ideas"** (violet switch) / Button **"Create event"**
- **Validation:** "Deadlines must be in the future", "RSVP deadline must be after voting deadline".

### 5.14 One-Sentence Planner — `/events/quick-plan`
- **Layout:** Back + title → large white multi-line input (radius 24) with sparkle icon → **example chips** (lavender pills) → group selector → orange button → result cards.
- **Text:** **"What does your group feel like doing?"** / placeholder "e.g. 6 friends, Sunday evening, ₹1000 each, not too far" / chips: **"6 friends, Sunday evening, ₹1000 each, not too far"**, **"Birthday dinner, Friday, vegetarian"** / group selector "Choose group (optional)" / Button **"Generate plans"**
- **Result cards (3):** header chip "Plan A / B / C", title, day & time, "₹700–₹900 per person", travel "20 min away", three mini score dots (Availability, Budget, Interest), buttons **"Vote"** (orange) · **"Lock this plan"** (violet outline, organizer only)
- **Generating state:** skeleton cards + rotating text "Reading your constraints…", "Comparing options…", "Building your plans…"
- **No results:** "We couldn't find a great match. Try relaxing a constraint."

### 5.15 Event Hub — `/events/:eventId`
*(Layout of reference screen 3 — detail screen)*
- **Hero (top ~35 %):** lavender (`accentSoft`) area with big event emoji/illustration centered, faint shapes; **back circle** top-left; **share** and **favourite** circles top-right.
- **Content sheet (white-cream, radius 28 top corners, overlaps hero):**
  1. Title row: **event title** (Headline) + status chip at right (badge style)
  2. Subtitle (grey): group name
  3. **Decision banner** (peach `primarySoft` rounded card)
  4. **3 info chips** in a row (e.g. "Sat 6:30 PM", "₹800 / person", "Fits budget")
  5. Section **"Your checklist"** with rows (done = green check, to do = orange dot, locked = grey lock)
  6. Section **"Five questions"**: 5 compact tiles What · When · Where · How much · Who's in
  7. Section **"Participation"**: avatar list with status dots + organizer **"Nudge pending members"**
  8. Section **"Ideas"** + "See all": preview cards
  9. **Recommendation card** with score ring (when computed)
- **Sticky bottom bar:** orange pill button (+ white circular chat/nudge icon button on the right — exactly like "Adopt Buddy" + chat circle)
- **Text by state:**

| State | Banner | Sticky button |
|---|---|---|
| Draft | "Finish setting up your event" | **"Open for inputs"** |
| Collecting | "Collecting everyone's inputs (4 of 6 done)" | **"Request AI recommendation"** |
| Voting | "Voting open — closes in 2 days" | **"Open voting"** / **"Send reminders"** |
| Recommended | "Top pick: Bowling, Saturday 6:30 PM" | **"Lock plan"** |
| Locked | "Plan locked 🔒" | **"View final plan"** |
| Completed | "This plan is completed" | — |

- **Checklist rows:** "Constraints", "Availability", "Budget", "Ideas (optional)", "Vote", "RSVP", "Payment"
- **Members (non-organizer):** sticky button shows **their next step**, e.g. "Add my constraints", "Vote now".

### 5.16 My Constraints — `/events/:eventId/constraints`
- **Layout:** Title → big white input (mic icon bottom-right) → orange **"Understand"** → chips grouped by type → bottom buttons.
- **Text:** **"Tell us what works for you"** / placeholder "Free after 6, max ₹800, no outdoor stuff" / **"Understand"** / group headers: **Time · Budget · Category · Dietary · Travel · Vibe · Attendance** / chip: icon + text + **Hard/Soft toggle** + edit + delete / budget chip has 🔒 "Only you can see this" / buttons **"Add another"** (outlined) · **"Save constraints"** (orange)
- **Hard chip:** violet fill. **Soft chip:** lavender outline.
- **States:** parsing (shimmer chips), failure "Couldn't understand that. Retry or add manually", nothing found "Try: 'Free after 6pm, max ₹800'".

### 5.17 My Availability — `/events/:eventId/availability`
- **Layout:** Title → horizontal **date strip** (selected date = orange pill, today = violet ring) → time grid grouped Morning / Afternoon / Evening / Night (selected slots = orange fill, disabled = grey) → quick-action chips → overlap heat rows → button.
- **Text:** **"When are you free?"** / chips **"Free all day"**, **"Evenings only"**, **"Copy to all days"** / section **"Group overlap"** — "4 of 6 free" (counts only) / Button **"Save availability"**
- **Heat colours:** `#E9E3F7` → `#6C4FD1` (low → high).

### 5.18 My Budget (private) — `/events/:eventId/budget`
- **Layout:** Violet lock icon in lavender circle → title → explanation card → big ₹ input (centered, Display size) → slider (orange thumb) → quick-pick chips → "flexible up to" field → button → footer note.
- **Text:** **"Your budget"** / "🔒 Only you can see this" / chips **₹300 · ₹500 · ₹800 · ₹1000 · ₹1500** / "Flexible up to (optional)" / **"Save"** / footer: *"The group only sees whether a plan fits everyone's budget."*

### 5.19 Ideas List — `/events/:eventId/ideas`
- **Layout:** Title → **segmented control** (All / Mine / AI suggested; selected = orange pill) → idea cards → orange FAB **"Add idea"** → organizer button.
- **Text:** **"Ideas"** / segments **All · Mine · AI suggested** / card: "Bowling • Food • ₹800 / person • Thane • 2 hrs", source badge **"AI"** (violet) or **"Member"** (grey) / FAB **"Add idea"** / organizer **"Suggest more with AI"**
- **Empty:** **"No ideas yet. Add one or let AI suggest some."**
- **Tap:** bottom sheet with details, Edit / Delete (own ideas).

### 5.20 Add / Edit Idea — `/events/:eventId/ideas/add`
- **Layout:** Title → fields → category circle chips (Food, Movie, Sports, Adventure, Trip, Music, Games, Other) → button.
- **Text:** **"Add an idea"** / "Title" / "Category" / "Estimated cost per person (₹)" / "Location" / "Duration" / "Preferred time (optional)" / "Notes" / Button **"Add idea"** (edit mode: **"Save changes"**)
- **Validation:** "Title is required", "Cost can't be negative".

### 5.21 Ranked Voting — `/events/:eventId/vote`
- **Layout:** Title → instruction → countdown pill (amber) → reorderable idea cards (rank number in orange circle, drag handle right) → "Not interested" section → sticky button.
- **Text:** **"Rank your favourites"** / "Drag to rank your favourites. Top = most wanted." / countdown "Closes in 2d 4h" / row action "Remove from my ranking" / section **"Not interested"** / sticky **"Submit my ranking"** → after submit: green banner **"Ranking saved"** + text button **"Edit"**
- **After lock:** read-only, banner "Voting is closed".

### 5.22 Recommendation (Group Fit Results) — `/events/:eventId/recommendation`
- **Layout:** Lavender hero with **score ring** counting up → white sheet: plan card → score bars → runner-ups carousel → buttons.
- **Text:** Computing: "Crunching everyone's preferences…" / ring label **"Group Fit"** / plan card: title, "Saturday, 6:30 PM", "₹800 per person", chips **"5/5 can attend"**, **"Fits everyone's budget"** (or "Over budget for 2 people") / section **"Score breakdown"**: **Availability · Budget Fit · Preference · Travel · Group Fairness** (each with %) / section **"Runner-up plans"** with **"Compare"** / buttons **"Why this plan?"** (outlined) · **"Try What-If"** (outlined violet) · **"Lock this plan"** (orange, organizer only)
- **Deadlock banner (peach):** **"We found a compromise"** → opens 5.24
- **Stale banner (amber):** "Inputs changed since this was calculated" + **"Recompute"**
- **Not computed:** "No recommendation yet" + organizer **"Request AI recommendation"**

### 5.23 Why This Plan? — `/events/:eventId/recommendation/why`
- **Layout:** Title with plan name → checklist rows (green ✓ / amber ! / red ✕ icon in tinted circle + one sentence) → expandable card → share button.
- **Text:** **"Why Bowling on Saturday?"** / ✓ "Everyone is free Saturday evening" / ! "One person prefers a cheaper option" / ✕ "Not great for Sunday travellers" *(backend text; examples only)* / expandable **"How the score is calculated"** (describes Availability, Budget Fit, Preference, Travel, Fairness in friendly words) / **"Share explanation"**

### 5.24 Deadlock Resolver — `/events/:eventId/compromise`
- **Layout:** Lavender hero with split-icon illustration → headline → tie summary → compromise card(s) → satisfaction row → buttons.
- **Text:** **"Votes are split — we found a compromise"** / "3 votes Bowling, 3 votes Movie" / card: **"Movie + Dinner"**, "Saturday, 7:00 PM", "₹900 per person" / satisfaction: avatar + % per member (green ≥ 80, amber 50–79, red < 50) / buttons **"Accept compromise"** (orange) · **"See other compromises"** (outlined) · **"Back to results"** (text)
- **States:** Generating, none found ("Try relaxing a constraint"), accepted (green banner).

### 5.25 What-If Simulator — `/events/:eventId/what-if`
- **Layout:** Pinned summary card (peach) → scenario chips (lavender pills) → free-text box → controls (slider, availability toggles, day selector) → result list with ▲▼ deltas → chart → new-recommendation card → buttons.
- **Text:** **"What if…?"** / chips **"Budget drops to ₹500"**, **"Someone can't come Saturday"**, **"Move to Sunday"**, **"Add one more person"** / textbox "Describe a change…" / delta rows: "Bowling 92 → 85 ▼ 7" (red) / "Movie 78 → 88 ▲ 10" (green) / banner **"New top pick: Movie Night"** / buttons **"Reset scenario"** (outlined) · **"Apply as event update"** (orange, organizer, confirm dialog "Apply these changes to the event?")
- Slider never shows others' budgets.

### 5.26 WhatsApp Import — Upload — `/events/:eventId/import`
- **Layout:** Title → 3-step numbered card (orange number circles) → dashed lavender upload box → privacy note → file preview → button.
- **Text:** **"Turn your chat into a plan"** / steps: **1. Open the WhatsApp chat · 2. Tap More → Export chat · 3. Choose "Without media"** / **"Choose exported file"** (outlined, accepts .txt / .zip) / privacy: *"Your chat is processed to find plans and is not stored after processing."* / file row "chat.txt • 240 KB" / **"Analyse chat"** (orange)
- **Validation:** "Unsupported file type", "File is too large".

### 5.27 WhatsApp Import — Processing & Review — `/events/:eventId/import/:jobId`
- **Processing:** centered lottie + 5 stage rows (check when done): **Reading messages · Finding ideas · Spotting availability · Detecting budgets · Building plan**
- **Review layout:** summary card → sections with checkboxes (orange checked state).
- **Text:** Summary **"200 messages → 4 ideas, 6 availability hints, 3 budget mentions"** / **"Extracted ideas"** (accept/reject) / **"Availability hints"** (editable) / **"Budget mentions"** (organizer only, 🔒) / **"Preferences & objections"** / **"Who hasn't responded"** + **"Nudge them"** / **"Map participants"** (chat name → group member / "Invite") / Button **"Create event and compute plan"**
- **Failure:** "We couldn't read this chat" + **"Retry"** (file kept).

### 5.28 Lock Plan — `/events/:eventId/lock`
- **Layout:** Title → plan summary card → editable fields → split toggle → note → deadline → **hold-to-lock** coral/orange pill.
- **Text:** **"Lock this plan"** / summary: title, date & time, "₹800 per person", "~5 attending" / fields "Confirm date", "Confirm time", "Venue" / toggle **Equal split | Custom split** / note "Everyone will be notified" / "RSVP deadline" / button **"Hold to lock 🔒"**
- **After success:** confetti lottie → Final Plan.

### 5.29 Final Plan & RSVP — `/events/:eventId/plan`
- **Layout:** Green-tint "locked" banner → plan card (hero-like, lavender tint) → RSVP row → attendance → buttons.
- **Text:** banner **"Plan locked 🔒"** / card: title, date, time, venue, "₹800 per person", fit score / **"Are you in?"** with three big pills **In** (green) · **Maybe** (amber) · **Out** (red) — selected = filled, others = outlined / countdown "RSVP closes in 1 day" / attendance groups **In · Maybe · Out · Pending** with avatars / buttons **"Add to calendar"**, **"Share summary card"**, **"Open payments"** (orange) / link **"Why this plan?"**
- **Overflow (organizer):** "Unlock and reopen" (warning "RSVPs will reset").

### 5.30 Payments — `/events/:eventId/payments`
- **Layout:** Totals card (peach) → split mode toggle → **"Your payment" white card** → tracker list → payee line.
- **Text:** "Total ₹4,000" / "₹800 per person" / toggle **Equal | Custom** / **"You owe ₹800"** / **"Pay with UPI"** (orange) / **"I've paid"** (outlined) / optional "UPI reference" / **"Who has paid"** — chips **Pending** (amber) · **Marked paid** (violet) · **Confirmed** (green); organizer actions **"Confirm"**, **"Send reminder"** / "Pay to: name@upi" with edit icon (organizer)
- **States:** "No UPI app found — **Copy UPI ID**", "Payment cancelled", celebration "Everyone has paid 🎉".
- Footnote: "AgreeGo never handles your money."

### 5.31 Share Summary Card — `/events/:eventId/share`
- **Layout:** Card preview (large, centered) → template pills → buttons.
- **Text:** **"Share your plan"** / card contents: event title, date, time, place, "₹800 per person", "5 confirmed", AgreeGo logo / templates **Light · Dark · Colorful** / buttons **"Share to WhatsApp"** (orange) · **"Save image"** (outlined) · **"More"** (text)

### 5.32 Activity — `/notifications` (Tab 3)
- **Layout:** Title → segmented control → grouped list (Today / Yesterday / Earlier).
- **Text:** **"Activity"** / segments **Needs action · All** / item: tinted icon circle, message ("Voting is open for Saturday Bowling"), relative time "2h ago", unread dot (orange) / **"Mark all as read"**
- **Empty:** **"You're all caught up"**

### 5.33 Profile — Tab 4
- **Layout:** Lavender header with large avatar → name → masked phone → UPI ID → two stat cards → list buttons.
- **Text:** "+91 98•••••210" / stats **"Events planned"**, **"Plans attended"** / rows **"Edit profile"**, **"Settings"**, **"Help and feedback"**, **"Log out"** (red text)

### 5.34 Edit Profile
- **Text:** **"Edit profile"** / "Change photo" / "Name" / "UPI ID" / **"Save"**

### 5.35 Settings — `/settings`
- **Sections (white grouped cards):**
  - **Appearance:** Light · Dark · System
  - **Language:** English (Hindi, Marathi ready)
  - **Notifications:** toggles — "Voting reminders", "RSVP reminders", "Payment reminders", "Plan changes"
  - **Privacy:** "How private budgets work", "Export my data", **"Delete account"** (red, confirm dialog)
  - **About:** Version, Terms, Privacy policy, Licenses
  - **"Log out"**

---

## 6. Global States (every screen)

| State | Visual |
|---|---|
| Loading | Skeleton shimmer using `surfaceWarm` shapes (never a bare spinner on lists) |
| Empty | Lavender blob illustration + one sentence + one orange CTA |
| Error | Soft red icon, message, **"Retry"** secondary button |
| Offline | Amber strip: "You're offline — showing saved data" |
| Stale | Amber banner with **"Recompute"** / **"Refresh"** |
| Success | Green snackbar with ✓, auto-dismiss 3 s |

---

## 7. Interaction & Motion Notes

- Orange buttons: scale to 0.97 on press (150 ms).
- Category selection: ring animates in violet (150 ms).
- Score ring: count-up 600–900 ms, gradient stroke.
- Lock celebration: confetti lottie (≥ 600 ms), respects reduce-motion.
- Hero → sheet transition on Event Hub: sheet slides up 300 ms.
- Bottom "+" FAB: rotates 45° when its sheet opens.

---

## 8. Accessibility

- Contrast: white text on `#F7882F` is large-text only (button labels are 14 sp SemiBold+ → keep ≥ 16 sp for buttons or use `primaryDark #E97512`-based text-on-button check in testing).
- Touch targets ≥ 48 dp. Text scales to 200 %. Semantic labels on every icon-only button (back, share, chat, heart).
- Never rely on colour alone: In/Maybe/Out chips also carry icon + label.

---

## 9. Build Order for AI Tools

1. `core/theme` — tokens from Section 2 (light + dark).
2. `shared/widgets` — components from Section 4 + bottom nav (3.2).
3. Welcome → Auth → Profile setup (5.2–5.5).
4. Home + Groups (5.6–5.12).
5. Event Hub (5.15) — most important screen, matches the detail-screen layout.
6. Remaining event screens in architecture order (5.13–5.31).
7. Activity, Profile, Settings (5.32–5.35).

**Master prompt addition:** *"Follow `AgreeGo_UI_Design.md` exactly for colours, text, shapes and layout. Use only theme tokens. Do not invent new colours or strings."*

---

*End of document — AgreeGo Mobile UI Design Spec*
