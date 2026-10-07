# 🎨 Web UI Guide
### Replicating the "Voom" Dashboard Style for the Event Co-Planning Platform

> **Purpose:** This guide describes how to reproduce the look and feel of the reference dashboard (warm off-white canvas, orange accent, dark-navy contrast, soft rounded cards, left sidebar) across **every page** of our web app. It contains no code, only design rules and page-by-page layouts. Use it together with `WEB_ARCHITECTURE.md` (pages and flows) and `SOLUTION.md` (features).
>
> **Note:** Colour values below are close approximations taken from the reference screenshot. Fine-tune them with a colour picker on the original design if you want an exact match.

---

## 1. Reference Design Analysis

### What the reference UI does well

| Trait | Observation |
|---|---|
| **Warm, calm canvas** | Off-white / cream page background with pure-white cards floating on it |
| **One strong accent** | A single vivid orange used for actions, active states, charts and highlights |
| **Dark contrast** | Deep navy/near-black used sparingly: icon buttons, active date blocks, secondary chart series |
| **Soft geometry** | Large corner radii on cards, pill-shaped buttons, circular icon containers |
| **Clear hierarchy** | Small grey label above a large bold number; section title top-left, small control top-right |
| **Dashboard grid** | Left sidebar, a wide main column of cards, and a narrower right column for "what's next" |
| **Image-led content** | Event cards use photography with a small floating category pill |
| **Data made friendly** | Donut, bar and progress charts using only 2–3 colours |

### How we adapt it

The reference is a **ticket-sales / event-management** dashboard. Ours is a **friend-group planning** product. We keep the visual language and swap the data meaning:

| Reference widget | Our equivalent |
|---|---|
| Upcoming Events / Total Bookings / Tickets Sold stat cards | Needs Your Attention / Active Events / Locked Plans / Pending Payments |
| Ticket Sales donut | Group response status (Responded / Pending / Declined) or RSVP split (In / Maybe / Out) |
| Sales Revenue bar chart | Group Fit Score trend or spending per month |
| Popular Events progress bars | Most-voted categories (Bowling, Movie, Dinner…) |
| All Events image cards | Active event / idea cards |
| Upcoming Event feature card | Next locked plan or current leading recommendation |
| Calendar + event list | Friends' plans calendar with upcoming plan list |

---

## 2. Design Tokens

### 2.1 Colour Palette

| Token | Role | Approx. Value |
|---|---|---|
| **Primary Orange** | Buttons, active nav, chart primary, selected date, highlights | `#F97316` family (vivid orange) |
| **Orange Hover/Dark** | Pressed and hover states | A shade darker than primary |
| **Orange Tint** | Active nav background, soft badges, icon circles' halo | Very light peach (~10% orange) |
| **Ink / Navy** | Icon buttons, dark date block, secondary chart series, headings | Near-black navy `#12141F` family |
| **Page Background** | App canvas | Warm off-white `#F6F5F3` family |
| **Surface** | Cards, panels | Pure white |
| **Sidebar Background** | Left nav | Slightly warmer white than cards (cream) |
| **Muted Surface** | Chips, percentage pills, inactive buttons | Light grey `#F0F0F0` family |
| **Text Primary** | Titles, numbers | Ink / Navy |
| **Text Secondary** | Labels, captions, placeholders | Mid grey |
| **Border** | Hairlines, outlined cards | Very light grey; featured card uses an **orange outline** |

**Semantic colours (for our scores and statuses)**

| Meaning | Colour use |
|---|---|
| High fit / Paid / In | Green (soft, not neon) |
| Medium fit / Maybe / Pending | Amber (keep distinct from brand orange by using a yellower tone and an icon) |
| Low fit / Out / Overdue | Soft red |
| Brand actions | Orange only |

> **Rule:** Orange means "act or highlight." Never use orange as a *warning* colour, so brand and semantic meanings never clash. Pending/warning states use amber with an icon.

### 2.2 Typography

- **Family:** A clean geometric/neo-grotesque sans (e.g., Inter, Plus Jakarta Sans, or Manrope). One family only.
- **Scale**

| Use | Size feel | Weight |
|---|---|---|
| Page title (e.g., "Dashboard") | Large (28–32px) | Bold |
| Section title (e.g., "Ticket Sales") | 18–20px | Semibold |
| Big stat number | 28–36px | Bold |
| Card title | 16–18px | Semibold |
| Body | 14–15px | Regular |
| Label / caption | 12–13px | Regular, grey |
| Pill / chip text | 12px | Medium |

- Numbers use tabular figures where possible so counters don't jitter.
- Subtitle under page title (e.g., "Hello Tife, welcome back!") is small and grey.

### 2.3 Shape, Spacing, Elevation

| Property | Rule |
|---|---|
| **Card radius** | Large, ~20–24px |
| **Image radius** | ~16–20px inside cards |
| **Buttons** | Fully rounded pill |
| **Chips / tags** | Fully rounded pill |
| **Icon containers** | Perfect circles |
| **Inputs** | Fully rounded pill (search) or 14–16px radius (forms) |
| **Spacing scale** | 4 / 8 / 12 / 16 / 24 / 32; cards separated by ~20–24px gutters; inner card padding ~20–24px |
| **Elevation** | Almost flat: cards are white on cream with at most a whisper-soft shadow. Floating tooltips get a slightly stronger shadow. |
| **Outer frame** | The app can sit inside a large rounded container with generous outer margin (nice for screenshots and demo) |

### 2.4 Iconography
- Outline icons, consistent 1.5px stroke, rounded caps (Lucide or Phosphor style).
- Sidebar icons ~20px; stat-card icons sit inside **solid orange circles** with white outline icons.
- Header icon buttons are **dark navy circles** with white icons.

---

## 3. Global Layout

```
┌──────────────────────────────────────────────────────────────────────────┐
│ ┌──────────┐ ┌──────────────────────────────────────────────────────────┐│
│ │          │ │ HEADER: Title + greeting │ Search │ 🔔 ⚙ │ Avatar+Name   ││
│ │ SIDEBAR  │ ├──────────────────────────────────────────────┬───────────┤│
│ │          │ │ MAIN COLUMN (cards grid)                     │ RIGHT     ││
│ │ Logo     │ │                                              │ COLUMN    ││
│ │ Nav      │ │                                              │ (what's   ││
│ │ items    │ │                                              │  next)    ││
│ └──────────┘ └──────────────────────────────────────────────┴───────────┘│
└──────────────────────────────────────────────────────────────────────────┘
```

### 3.1 Sidebar (Left)
- Width ~240px on desktop, white/cream background, full height, rounded outer corner.
- **Top:** Logo (orange mark + wordmark in dark text).
- **Nav list:** icon + label rows with generous vertical spacing.
  - **Active item:** orange text and icon, a very light peach background pill, and a small **orange vertical bar on the far left edge**.
  - **Inactive:** dark grey text and icon; hover shows a faint grey background.
- **Our nav items:** Dashboard · Groups · Events · Calendar · Payments · Import Chat · Notifications · Profile
- **Bottom (optional):** a small card "Invite friends" with orange button, or the user's group switcher.
- **Collapse behaviour:** On tablets it collapses to icons only; on mobile it becomes a bottom tab bar (see Section 8).

### 3.2 Header (Top)
- Sits in a soft rounded bar, aligned with the main column.
- **Left:** Page title (bold) with a small grey greeting/subtitle beneath.
- **Right cluster (left→right):**
  1. **Search pill:** wide, light grey fill, placeholder "Search anything", magnifier icon at the right inside the pill.
  2. **Notification button:** dark navy circle, bell icon, small **orange dot** when unread.
  3. **Settings button:** dark navy circle, gear icon.
  4. **User block:** round avatar, name in bold, role/status below in grey (e.g., "Organizer").
- Inside an event, the title area also shows the event name and a status badge.

### 3.3 Main and Right Columns
- **Main column:** card grid. Rows of 3 small stat cards, then 2-column rows for charts, then a full-width "All items" section.
- **Right column (~320–340px):** a tall white panel containing a featured card, a mini calendar and a short list. On pages that don't need it, the main column expands to full width.
- Column gutters equal the card gutters so the whole page feels like one tidy grid.

---

## 4. Component Library (Visual Specs)

### 4.1 Stat Card
- White card, small radius, horizontal layout.
- **Left:** orange solid circle (~48px) with a white icon.
- **Right:** small grey label on top, large bold number below.
- Optional tiny trend chip (green up / red down) at the far right.

### 4.2 Section Card
- White card with title top-left (semibold) and a **small light-grey dropdown pill** top-right (e.g., "This Week ▾", "Last 8 Months ▾", "Popular ▾").
- Content below with 20–24px padding.

### 4.3 Donut Chart
- Thick ring with rounded segment ends; segments in **orange, navy, and light lavender-grey**.
- Centre shows a small grey label ("Total Responses") over a large bold number.
- **Legend below** as rows: a thin vertical colour bar, label, bold value, and a grey rounded **percentage chip** on the right.

### 4.4 Bar Chart
- Minimal grid: faint horizontal lines with grey y-axis labels, month labels below.
- Bars are **orange, rounded at the top**; neighbouring "ghost" bars are very pale to give depth.
- Hovered bar shows a **white floating tooltip** with a small label and bold value.
- Legend top-right with small dots (series name + orange dot).
- Large total figure with a grey label above the chart.

### 4.5 Progress-Bar Rows ("Popular" list)
- Each row: category name at left, then a wide pale track containing a filled pill.
- Fill colours cycle **orange → navy → light grey**; percentage text inside the fill, count text at the right inside the track.

### 4.6 Content Card (Image Card)
- White card, image on top with large radius.
- **Category pill** floats at the top-left of the image (white pill, small dark text).
- Title in semibold (two lines max), location/subtitle in grey, price or key figure at the bottom in bold.

### 4.7 Featured Card (Right Column)
- Thin **orange outline** around the card (the only outlined card on the page).
- Large image with category pill, then title, location, two-line description, and a footer row: a calendar icon with date and time on the left, and an **orange pill "View Details" button** on the right.

### 4.8 Mini Calendar
- Month label with dropdown on the left; two small circular **prev/next** buttons on the right.
- Weekday letters in grey; out-of-month days in faint grey.
- **Selected day:** solid orange circle with white number.
- **Days with plans:** a tiny orange dot below the number.

### 4.9 Upcoming List Item
- Rounded light-grey row.
- **Left date block:** small square with day number and weekday; **navy** for normal, **orange** for the next/active one.
- **Right:** title in semibold, subtitle in grey, then tiny meta icons (category, time).

### 4.10 Buttons

| Type | Look |
|---|---|
| Primary | Orange pill, white bold text |
| Secondary | White or light-grey pill, dark text |
| Dark | Navy pill/circle, white text/icon |
| Ghost | Text only with orange hover |
| Destructive | Soft red text/outline, never solid red by default |

### 4.11 Pills, Chips, Badges
- Category tags: white pill with dark text on images; light-grey pill elsewhere.
- Status badges: soft tinted background with matching darker text (green, amber, red, orange).
- Percentage chips: light grey rounded rectangle with bold dark text.

### 4.12 Inputs
- Search and prompt inputs: large pill, light grey fill, no heavy border; focus adds a thin orange ring.
- Form fields: white, rounded 14px, soft border; focus ring orange; helper text grey; error text soft red.

### 4.13 Avatars
- Circular; group avatars overlap in a stack with a white ring; "+3" overflow shown as a grey circle.

### 4.14 New Components for Our Product (in the same visual language)

| Component | Description |
|---|---|
| **Group Fit Score Ring** | Big donut-style ring in orange, centre shows the percentage in bold; ring colour shifts to green/amber/red on semantic thresholds only for score meaning |
| **Score Breakdown Bars** | Reuse progress-bar rows: Availability, Budget fit, Preference, Travel, Fairness |
| **Why-This-Plan Checklist** | White card with green check circles and one-line reasons |
| **Constraint Chip** | Pill with icon, label and a small "hard/soft" toggle; orange tint when AI-extracted |
| **Member Satisfaction Row** | Avatar + name + thin bar + percentage chip |
| **Delta Badge** | Small pill with ↑ green or ↓ red and the percent change (simulator) |
| **Compromise Card** | Featured-card style with orange outline and a "✨ New: nobody proposed this" tag |
| **Stepper** | Horizontal row of circles connected by a line; done = solid orange with check, current = orange ring, upcoming = grey |
| **Current Decision Strip** | Slim card under the header: orange icon circle, bold leading plan text, grey "Waiting on 2 people" |
| **Response Matrix** | Table of members × steps with ticks in orange circles and grey dashes |
| **Time Grid Cell** | Rounded square cells; free = orange tint, mostly free = lighter tint, busy = grey; heat view uses orange opacity levels |
| **Drag-Rank Item** | White row with a drag handle, rank number in an orange circle, idea title and cost |
| **Payment Status Chip** | Green Paid, amber Pending, red Overdue |
| **Upload Dropzone** | Large dashed-outline rounded card with orange upload icon circle |

---

## 5. Motion & Interaction

| Element | Behaviour |
|---|---|
| Page transitions | Short fade and 8px upward slide |
| Cards | Subtle lift (slightly stronger shadow) on hover |
| Charts | Bars grow from the baseline; donut sweeps in; numbers count up |
| Group Fit Score | Ring animates to its value; percentage counts up; breakdown bars fill in sequence |
| Reordering | Smooth list reorder when a vote or ranking changes |
| AI "thinking" | Staged label rotation with an orange pulsing dot ("Reading preferences → Comparing options → Balancing fairness") |
| Success (lock plan) | Brief confetti in orange and navy plus a check circle |
| Reduced motion | All of the above degrade to simple fades when the user prefers reduced motion |

---

## 6. Page-by-Page UI Specifications

Layout shorthand: **[S]** = sidebar visible, **[R]** = right column visible, **[F]** = full-width main area.

---

### 6.1 Landing Page `/` (public, no sidebar)

- **Background:** warm off-white with a soft orange glow behind the hero.
- **Top bar:** logo left; "How it works", "Login" ghost link, and orange pill "Get Started" at the right.
- **Hero (centered):**
  - Large bold headline with one key word highlighted in orange.
  - Grey subtext.
  - **Prompt box:** very large white pill input, "What does your group feel like doing?", with an orange circular send button at the right end. Beneath it, three light-grey example-prompt pills.
  - Secondary button: "Import WhatsApp chat" (white pill with a chat icon).
- **Instant results:** below the prompt, three **plan cards** side by side (Plan A emphasised with orange outline). Each shows category pill, title, time, cost range, travel, a small fit-score ring, and "Vote" / "Lock this plan" buttons.
- **Problem → Solution strip:** two cards, a messy chat bubbles card (grey) vs a clean plan card (white with orange outline), connected by an arrow.
- **Feature highlights:** 5 icon-circle cards in a grid (orange circles, white icons).
- **How it works:** 4 numbered steps with a connecting line, reusing the stepper style.
- **Final CTA:** a dark navy rounded banner with white text and an orange button.
- **Footer:** minimal, grey text.

---

### 6.2 How It Works `/how-it-works` (public)
- Same top bar. Vertical sequence of alternating text/visual rows.
- Pipeline diagram as a horizontal stepper: Ideas → Preferences → Compare → Agreement → Commitment → Final Plan.
- A small interactive card with a slider that changes a fit-score ring live.
- Closing orange CTA.

---

### 6.3 Login & Verify `/login`, `/verify` (no sidebar)
- Centered white card (~420px) on the cream background, with a large soft orange blob behind it.
- Logo at the top, bold title, grey helper text.
- Phone/email pill input, orange full-width "Continue" button.
- Verify screen: 6 rounded OTP boxes, resend link in orange, small "Change number" ghost link.
- On first login: a second step asks for display name and a choice of avatar colour (row of coloured circles).

---

### 6.4 Invite Landing `/join/[inviteCode]` (no sidebar, mobile-first)
- Centered card on cream.
- **Top:** group name with overlapping avatar stack.
- **Event preview:** event title, organizer line, deadline chip (amber if close).
- **Name input** (pill) and orange "Join the plan" button; below it a ghost "I already have an account".
- Invalid/expired: friendly illustration, grey text, orange "Go to home" button.
- Locked event: shows the final plan card in read-only mode.

---

### 6.5 Dashboard `/dashboard` [S][R] ⭐ (closest match to the reference)

**Header:** Title "Dashboard", subtitle "Hello {name}, welcome back!"

**Main column**
1. **Row of 3–4 stat cards:** Needs Your Attention · Active Events · Locked Plans · Pending Payments (orange circle icons).
2. **Row of two cards:**
   - *Left, Group Responses donut* (Responded / Pending / Declined) with legend rows and percentage chips; dropdown "This Week".
   - *Right, Fit Score Trend* bar chart across recent events or spending per month; dropdown "Last 6 Months"; hover tooltip.
3. **Popular Ideas card:** progress-bar rows for categories (Bowling, Movie, Dinner), with the percentage inside the fill and the count at the right.
4. **"Needs your attention" list** (above or beside the donut on smaller screens): compact rows, each with a status badge and an orange "Respond" pill.
5. **All Events** section with "View All" pill at the right: three image cards (category pill, event title, group name, date, current leading plan or progress "4/6 responded").

**Right column**
- **Upcoming Plan** featured card (orange outline) with image, category pill, title, location, description, date/time, "View Details" button.
- **Mini calendar** with dots on days with plans and orange selected day.
- **Upcoming list** with navy/orange date blocks.

**Empty state:** friendly illustration in the donut area, text "Plan your first outing", orange "Create event" button.

---

### 6.6 Create Group `/groups/new` [S][F]
- Page title "Create Group".
- Centered wide card: group name input, emoji/cover picker (row of circular options), optional description.
- Right side of the card: live **preview** of the GroupCard that updates as the user types.
- **Invite block:** link field with copy button, QR code tile, and a "Copy WhatsApp message" secondary pill.
- Orange "Create Group" pill at the bottom right.

### 6.7 Group Home `/groups/[groupId]` [S][R]
- Header strip: large cover image with rounded corners, group name, avatar stack, "Invite" orange pill.
- **Main:** tabs styled as pill toggles (Active · Past · Members). Active tab content shows image event cards; past events appear greyed with a "Completed" badge.
- **Right column:** group stats (Events planned, Plans locked, Favourite activity) as small stat cards, plus the mini calendar for the group.
- CTA: orange "Plan a new event" pill.

### 6.8 Group Members `/groups/[groupId]/members` [S][F]
- Table-style white card: avatar, name, role badge (Organizer in orange tint, Member in grey), response rate chip, overflow menu.
- Top right: "Regenerate invite link" secondary pill and "Invite" orange pill.
- Organizer-only remove action in soft red inside the overflow menu.

### 6.9 Group Settings `/groups/[groupId]/settings` [S][F]
- Stacked white cards: General, Notifications (toggle rows with orange switches), Danger Zone (soft red outline card with "Leave" and "Delete").

---

### 6.10 Create Event `/events/new` [S][F]
- Title "Create Event" with a subtitle "Choose how you want to start".
- **Three large option cards** side by side, each with an orange icon circle, title, description:
  1. ✨ Describe it
  2. 📝 Manual
  3. 💬 Import WhatsApp chat
- Selecting a card expands a panel below:
  - *Describe it:* big prompt pill + "Generate" orange button; then a **review card** with editable constraint chips (date range, budget, group size, candidate ideas).
  - *Manual:* clean two-column form card.
- Primary action "Create event" at the bottom right.

### 6.11 WhatsApp Import Wizard `/events/import` [S][F]
- Stepper across the top (Upload → Processing → Review → Create).
- **Step 1:** big dashed dropzone with an orange upload circle; collapsible "How to export your chat" accordion (Android / iOS tabs); privacy note in a soft peach box with a lock icon.
- **Step 2:** centered card with a looping progress ring and rotating stage labels (Reading messages → Finding ideas → Detecting availability → Detecting budgets).
- **Step 3:** review layout using **grouped section cards** (Ideas, Availability, Budgets, Preferences, Not responded). Each row shows extracted value in bold, original message snippet in a grey quote box, and confirm (green check), edit and delete icon buttons. Participant-mapping row uses dropdown pills.
- **Step 4:** success card with check circle and orange "See recommended plan" button.

---

### 6.12 Event Workspace Shell (applies to 6.13–6.21) [S][F]
- **Header:** event title, group avatar stack, status badge.
- **Current Decision strip** directly below (orange icon circle, bold text, grey sub-text).
- **Stepper** under the strip: Preferences → Ideas → Availability → Vote → AI Plan → Finalize → Pay. Completed steps are orange with checks; each step label is clickable.
- Main content in the same white-card style; on wide screens an optional right column holds "Group progress" (avatar list with tick status) and the invite card.

### 6.13 Event Overview `/events/[eventId]` [S][R]
- **Main:**
  - *Current Decision* hero card (orange outline) with plan title, fit ring and next-action orange pill.
  - *Response Matrix* card: members as rows, steps as columns, orange check circles, grey dashes; organizer sees a "Nudge" ghost button per pending member.
  - *Activity timeline* card: avatar, sentence, relative time, with a thin vertical line.
- **Right column:** Invite card (link, QR, WhatsApp share), deadline countdown chip, and mini calendar of candidate dates.

### 6.14 My Preferences `/events/[eventId]/preferences` [S][F]
- Large white card with a **multi-line rounded textarea** and a placeholder "Tell us anything: when you're free, your budget, what you'd love or hate…", with an orange "Understand" pill.
- Below: **"What we understood"** card containing constraint chips in orange tint (Time ≥ 6 PM, Budget ≤ ₹800, Outdoor ❌, Adventure +++), each with an edit icon and a Hard/Soft segmented toggle.
- **Quick helpers** (optional) in a second card: budget slider with orange thumb, dietary toggles, travel tolerance segmented control.
- **Privacy banner:** soft peach strip with lock icon: "Your budget is private. The group only sees whether a plan fits everyone."

### 6.15 Ideas `/events/[eventId]/ideas` [S][R]
- **Main:** "Add idea" collapsible card (title, category select, venue, cost, duration), then an **idea card grid** (image card style) with proposer avatar, cost chip and a reaction row (👍 🔥 😐).
- **Right column:** **AI Suggest** card with an orange ✨ header, 3–4 suggestion mini-cards, each with an "Add" circular orange button.
- Minimum-ideas hint as an amber banner when fewer than two exist.

### 6.16 Availability `/events/[eventId]/availability` [S][R]
- **Main:** large white card with day columns × time rows grid; cells are rounded squares. Legend row: Free (orange), If needed (light orange), Busy (grey). Segmented toggle: "My view / Group heat".
- **Right column:** **Best Slots** card listing the top three slots with attendee count chips and the first one highlighted with an orange date block (like the reference upcoming list).

### 6.17 Vote `/events/[eventId]/vote` [S][R]
- **Main:** card with drag-rank list; each row has handle, orange rank circle, thumbnail, idea title, cost chip, and a "Can't attend" ghost action.
- **Right column:** **Live Summary** card: donut or progress-bar rows of current rankings, and "4 of 6 voted" with an avatar stack.
- **Tie banner (if tied):** wide amber-tint card with navy button "Find a compromise".

### 6.18 AI Plan `/events/[eventId]/plan` [S][F] ⭐ (Hero page)
- **Top hero card** (orange outline, large):
  - Left: plan image, category pill, title, "Saturday · 6:30 PM", cost per person, travel time, "5/5 can attend" green chip.
  - Right: **Group Fit Score Ring** (large, animated, bold percentage).
- **Row of two cards:**
  - *Score Breakdown* with five progress-bar rows.
  - *Why this plan?* checklist with green check circles.
- **Member Satisfaction** card: avatar rows with thin bars and percentage chips.
- **Runner-Ups:** two compact image cards (Plan B/C) with fit percentages and a "Compare" ghost button.
- **Sticky action bar** at the bottom: ghost "Re-run", secondary "What-If", secondary "Deadlock Resolver", orange primary "Lock this plan" (organizer only).
- **Not enough responses:** card listing who is missing with nudge buttons and an outlined "Run with current data" pill.

### 6.19 What-If Simulator `/events/[eventId]/simulator` [S][F]
- **Left card (controls):** budget slider with orange thumb and live ₹ label, member-unavailable selector (avatar chips), day/time dropdown pills, category exclusion toggles, free-text "What if…?" pill input.
- **Right card (results):** grouped bars per plan, **current** (grey/navy) vs **simulated** (orange), each with a **Delta Badge**.
- **Banner:** when the recommendation changes, a peach card with "New recommendation: Sunday Movie (96%)".
- **Actions:** "Apply to plan" orange pill, "Reset" ghost.
- Simulation mode is signalled by a thin orange "Simulation" ribbon at the top of the content area.

### 6.20 Deadlock Resolver `/events/[eventId]/deadlock` [S][F]
- **Top:** two option cards face to face with a "VS" navy circle between them and a vote split bar beneath.
- **Centre:** large orange pill "Find a compromise ✨"; on click, a thinking animation.
- **Result:** one or more **Compromise Cards** (orange outline, "✨ New: nobody proposed this" tag) showing combined plan title, time, cost, and per-member satisfaction bars.
- **Footer actions:** "Put to quick vote" secondary, "Adopt as plan" orange (organizer).

### 6.21 Finalize `/events/[eventId]/finalize` [S][R]
- **Main:** *Plan Summary* card answering the five questions as five rows with orange icon circles: What · When · Where · How much · Who.
- *RSVP panel:* member rows with In / Maybe / Out segmented pills and a countdown chip.
- **Right column:** checklist card (minimum attendees met, everyone responded) and the orange "Lock Plan" button.
- **Lock dialog:** centered modal, white, large radius; shows impact summary; orange confirm and ghost cancel.
- **Success state:** confetti, large check circle, shareable plan card with "Add to calendar" and "Copy WhatsApp message" buttons.

### 6.22 Payments `/events/[eventId]/payments` [S][R]
- **Main:** *Cost Breakdown* card with line items and an Equal/Custom segmented toggle; *Per-person list* with avatar, amount in bold, status chip, and an orange "Pay via UPI" pill for the current user's row.
- **Right column:** summary stat cards (Total, Collected, Remaining) with a small donut of collected vs remaining.
- Organizer extras: "Remind all" secondary pill and per-row "Remind" ghost buttons.
- All paid: celebratory success card.

---

### 6.23 Public Plan Card `/p/[shareId]` (no sidebar)
- Centered, mobile-friendly **featured card** (orange outline): image, category pill, title, date/time, place, cost per person, attendee avatar stack.
- Orange "I'm in" pill and a ghost "Maybe".
- Small footer: "Planned with {App Name}" and a "Plan your own" link.

### 6.24 Profile `/profile` [S][F]
- Stacked cards: Profile (avatar upload circle, name, phone/email), UPI ID (optional), Notification toggles, Appearance (light/dark segmented), Sign out in soft red ghost style.

### 6.25 System Pages
- **404:** large orange "404" numerals, friendly line, orange "Back to dashboard" pill.
- **Error:** soft red icon circle, retry orange pill.
- **Loading:** skeleton cards matching each component's shape with a gentle shimmer.

---

## 7. Dark Mode Mapping

| Light | Dark |
|---|---|
| Cream page background | Deep navy-black |
| White cards | Slightly lighter navy surface |
| Navy icon buttons | Orange-tint or lighter navy buttons |
| Dark text | Near-white text |
| Grey chips | Elevated navy chips |
| Orange accent | Unchanged (slightly brighter for contrast) |

Charts keep orange as the primary series, with the secondary series switching from navy to a light lavender-grey.

---

## 8. Responsive Behaviour

| Breakpoint | Layout |
|---|---|
| **Desktop (≥1280px)** | Sidebar + main + right column |
| **Laptop / small desktop** | Sidebar + main; right column drops below main content |
| **Tablet** | Icon-only sidebar; cards in two columns |
| **Mobile (<768px)** | Bottom tab bar (Dashboard, Events, ➕ centre orange button, Calendar, Profile); header collapses to title + avatar; search becomes an icon; all grids become a single column; stat cards scroll horizontally as a snap row; large charts become swipeable; modals become bottom sheets; sticky action bars stick above the tab bar |

Invite, landing, and public plan pages are designed **mobile-first** since friends will open them from WhatsApp.

---

## 9. Content & Tone in the UI
- Friendly and short: "Waiting on Riya and Aman", "Nice, everyone fits the budget".
- Numbers always carry units (₹, %, min).
- Use real-looking sample data in every screenshot and demo (names, venues, costs).
- Always pair colour with an icon or text for status, so meaning never relies on colour alone.

---

## 10. Do & Don't

| ✅ Do | ❌ Don't |
|---|---|
| Keep orange for actions and highlights | Use orange for errors or warnings |
| Use white cards on the cream canvas with generous spacing | Add heavy borders or dark shadows |
| Keep charts to 2–3 colours | Introduce rainbow palettes |
| Use pills for buttons, chips and search | Mix square and pill buttons |
| Show one featured (orange-outlined) card per screen | Outline every card in orange |
| Animate score changes to show the AI working | Add decoration that doesn't carry meaning |
| Keep one clear primary action per view | Place multiple orange buttons competing for attention |

---

## 11. Implementation Order for the UI

1. **Tokens first:** colours, typography, radius, spacing, shadows as global design tokens (light and dark).
2. **App shell:** sidebar, header, right-column container, mobile tab bar.
3. **Base components:** buttons, inputs, chips, badges, avatars, cards, tabs, dropdown pills, modal.
4. **Data components:** stat card, donut, bar chart, progress rows, calendar, upcoming list item, image card, featured card.
5. **Product components:** fit score ring, breakdown bars, why-checklist, constraint chips, stepper, response matrix, time grid, drag-rank item, delta badge, compromise card.
6. **Pages in this order:** Dashboard → Event workspace shell → AI Plan → Preferences / Ideas / Availability / Vote → Landing → Invite → Simulator / Deadlock → Import wizard → Finalize / Payments → Public plan → Remaining pages.
7. **Polish:** animations, skeleton states, empty states, dark mode, responsive pass, accessibility pass (contrast on orange buttons, focus rings, reduced motion).

---

## 12. Prompt Summary for the Implementer

> Recreate the visual style of the reference "Voom" dashboard across the whole web app: warm off-white background, white rounded cards, a single vivid orange accent, dark-navy secondary elements, pill buttons, circular icon containers, a left sidebar with an orange active state, a header with a search pill, dark circular icon buttons and a user block, and a right-hand column with a featured card, mini calendar and upcoming list. Use the tokens in Section 2 and components in Section 4, build every page according to Section 6, and keep the AI Plan page (Group Fit Score ring, breakdown bars, "Why this plan?") as the visual centrepiece. Reserve orange for actions and highlights, use semantic green/amber/red only for scores and statuses, and make every page responsive and mobile-first as described in Section 8.
