# 🎯 AgreeGo - Event Co-Planning Platform for Friend Groups
### *From group-chat chaos to a locked plan, powered by an AI Group Decision Engine*

> **Hackathon Problem Statement #3:** A website where a group can propose event ideas, vote, split costs, and finalize plans without endless group-chat back-and-forth.

---

## 1. Problem Statement

Planning a simple outing with friends takes far more effort than the outing itself. Ideas, availability, budgets and replies are scattered across hundreds of group-chat messages. Nobody knows what the current decision is, the organizer ends up chasing people, and plans die or get delayed.

### The Core Problem

> **Groups struggle to convert multiple people's preferences into one agreed, actionable plan.**

### The Problem Chain

```
People have different ideas
        ↓
People have different availability
        ↓
People have different budgets
        ↓
Responses are scattered across chats
        ↓
Nobody knows the current decision
        ↓
Planning takes too much communication
        ↓
Plans get delayed, diluted, or cancelled
```

### Who Is Affected

| Persona | Pain Point |
|---|---|
| **The Organizer** | Chases everyone, interprets scattered replies, ends up making unpopular calls |
| **The Quiet Friend** | Never gets heard; preferences get lost in the noise |
| **The Budget-Conscious Friend** | Hesitates to say "that's too expensive" publicly |
| **The Flaky Friend** | No clear commitment point, so cancels at the last minute |

---

## 2. First-Principles Analysis

Strip away apps, WhatsApp, polls, and AI. What *must* happen for a group event to be successfully planned? The group must answer five questions:

| # | Question | Examples |
|---|---|---|
| 1 | **What?** | Movie, Bowling, Dinner, Trip, Concert |
| 2 | **When?** | Friday 7 PM, Saturday 5 PM, Sunday 2 PM |
| 3 | **Where?** | Venue / area / travel tolerance |
| 4 | **How much?** | Can everyone afford it? |
| 5 | **Who's in?** | Who is actually committed? |

Only when all five are resolved is a plan truly **final**. Everything else is secondary.

### The Fundamental Pipeline

```
Ideas → Preferences → Compare → Agreement → Commitment → Final Plan
```

### Key Insight

> Existing tools stop at **voting**. But voting only *counts* opinions. It does not *resolve* conflicting constraints. Real planning requires **negotiation across time, money, and taste**, which is a computation problem, not a polling problem.

---

## 3. Our Solution

**An AI-powered group decision engine that turns messy preferences, or even a raw WhatsApp chat, into one agreed, costed, committed plan.**

We are **not** building a polling app. We are building a system that:

1. **Understands** each friend's natural-language constraints
2. **Computes** the best plan using a transparent scoring model
3. **Explains** why that plan won
4. **Resolves** deadlocks by inventing compromises nobody proposed
5. **Locks** the plan with commitments and splits the cost

### Platforms

| Platform | Technology | Purpose |
|---|---|---|
| 📱 Mobile App | **Flutter** (Android + iOS) | On-the-go voting, push reminders, UPI payments |
| 🌐 Web App | **Next.js** | Organizer dashboard, shareable invite links, demo-ready UI |

Both clients share a single backend and AI layer.

---

## 4. How It Works (User Flow)

```
┌──────────────────────────────────────────────────────────────┐
│ 1. CREATE   Organizer creates a group / event (or imports    │
│             a WhatsApp chat) and shares an invite link       │
├──────────────────────────────────────────────────────────────┤
│ 2. CAPTURE  Each friend writes constraints in plain language │
│             "Free after 6, max ₹800, no outdoor stuff"       │
├──────────────────────────────────────────────────────────────┤
│ 3. PROPOSE  Friends add ideas (or AI suggests candidates)    │
├──────────────────────────────────────────────────────────────┤
│ 4. COMPUTE  AI converts text → structured constraints and    │
│             calculates the Group Fit Score for every option  │
├──────────────────────────────────────────────────────────────┤
│ 5. RECOMMEND  Top plan + "Why this plan?" explanation        │
│               (or a Deadlock Resolver compromise)            │
├──────────────────────────────────────────────────────────────┤
│ 6. CONFIRM  Everyone taps In / Maybe / Out → plan is locked  │
├──────────────────────────────────────────────────────────────┤
│ 7. PAY      Cost auto-split; UPI request sent to each member │
└──────────────────────────────────────────────────────────────┘
```

---

## 5. Core Features

These cover the baseline requirements of the problem statement.

| Feature | Description |
|---|---|
| **Group & Event Creation** | Create a group, invite via link / QR code, no mandatory sign-up friction |
| **Idea Proposals** | Any member can propose an activity, with time, place and estimated cost |
| **Voting & Ranking** | Ranked-choice voting (not just 👍/👎) to capture intensity of preference |
| **Availability Collection** | Each member marks free slots; overlaps are highlighted automatically |
| **Budget Collection** | Private max-budget input, never revealed to the group individually (see Privacy) |
| **Cost Splitting** | Equal or custom split, with UPI payment links and a "who has paid" tracker |
| **RSVP / Commitment** | In / Maybe / Out with deadlines and auto-reminders |
| **Live Plan Status** | Single source of truth showing the *current* decision, so nobody asks "so what's the plan?" |
| **Plan Finalization** | One-tap "Lock Plan" that notifies everyone and adds the event to calendars |
| **Notifications** | Push (mobile) + email / shareable summary card for WhatsApp |

---

## 6. 🚀 Innovation Features

### 🧠 Innovation #1: AI Consensus Engine & Group Fit Score

Instead of showing "Bowling: 3 votes, Movie: 3 votes" (still a deadlock), the system **negotiates the best plan** by scoring every option against everyone's real constraints.

**Example input: 5 friends**

| Friend | Constraints |
|---|---|
| A | ₹500 max, free Saturday |
| B | ₹1200 max, wants adventure |
| C | ₹800 max, free Sunday |
| D | Vegetarian, hates long travel |
| E | Flexible, prefers evening |

**Output**

```
Bowling
─────────────────────────
Availability      92%
Budget fit       100%
Preference        84%
Travel            90%
Group fairness    91%

GROUP FIT SCORE:  91%

✅ Recommended Plan
Bowling — Saturday 6:30 PM
Estimated cost: ₹750 / person
5/5 can attend · Fits everyone's budget
Runner-up: Movie
```

**Scoring model (transparent & tunable)**

```
GroupFit = w1·Availability + w2·BudgetFit + w3·Preference
         + w4·Travel      + w5·Fairness

Hard constraints (budget cap, dietary, "can't attend") → disqualify or heavy penalty
Soft constraints (taste, vibe, timing)                 → weighted score
Fairness = 1 − variance(individual satisfaction)  →  prevents one person always losing
```

---

### 💡 Innovation #2: "Why This Plan?" Explainable Recommendations

AI never just says *"Bowling selected."* It justifies the decision, which builds trust and reduces arguments.

```
Why Bowling won
✓ Everyone is available Saturday evening
✓ Fits all 5 members' budgets
✓ 4 of 5 ranked it in their top two
✓ Travel time under 25 minutes for everyone
✓ No dietary restrictions involved
```

---

### 🔥 Innovation #3: Deadlock Resolver (Generative Compromise)

When votes tie (e.g., 3 → Bowling, 3 → Movie), the AI **searches combinations and generates new options nobody originally proposed.**

```
🔥 We found a compromise!

Movie + Dinner
Saturday 7 PM · ₹650 / person

Satisfaction
A 90%   B 85%   C 95%
D 80%   E 88%   F 91%
```

```
Humans propose → AI understands constraints → AI searches combinations
              → AI proposes compromise → Group confirms
```

---

### ✨ Innovation #4: One Sentence → Complete Plan

A single prompt box on the homepage:

> **"What does your group feel like doing?"**
> *"6 friends, Sunday evening, around ₹1000 each, something fun but not too far."*

The system instantly returns ranked, costed, ready-to-vote plans:

```
✨ PLAN A — Bowling
Sunday · 6:00 PM · ₹700–₹900/person · ~20 min travel
Availability 6/6 · Budget 6/6 · Interest 5/6
[ Vote ]  [ Lock this plan ]

PLAN B — Escape Room
PLAN C — Dinner + Arcade
```

---

### 💬 Innovation #5: Natural-Language Constraint Negotiation

No 20-question forms. Each friend just writes naturally, and the AI converts it to structured data.

| Raw message | Extracted constraints |
|---|---|
| *"I'm free after 6 but don't want to spend more than ₹800."* | `time ≥ 18:00`, `budget ≤ 800` |
| *"Anywhere is fine but no outdoor activity."* | `outdoor = ❌` |
| *"I want something adventurous."* | `adventure = +++` |

The decision algorithm then runs on these structured constraints.

---

### 🎛️ Innovation #6: What-If Simulator

After a plan is computed, the organizer can tweak assumptions and **instantly see how the recommendation shifts.**

```
"What if budget drops to ₹500?"
  Bowling   65% ↓
  Movie     94% ↑
  Cafe      91% ↑

"What if Riya can't come Saturday?"
  Saturday Bowling   73%
  Sunday Movie       96%
  → New recommendation: Sunday Movie
```

Highly visual, interactive, and judge-friendly.

---

### 📲 Innovation #7: WhatsApp Chat Import → Structured Plan

> **Turn an unstructured WhatsApp conversation into an actionable event plan.**

Most planning already happens in WhatsApp, so we meet users where they are:

1. User taps **WhatsApp → Export Chat** and uploads the `.txt` / `.zip` into our app
2. AI parses the conversation and extracts:
   - Proposed ideas (*"let's do bowling"*)
   - Availability hints (*"I'm free Saturday after 6"*)
   - Budget mentions (*"₹800 is my limit"*)
   - Soft preferences and objections
   - Who has / hasn't responded
3. The engine auto-populates the event, runs the Group Fit Score, and produces a recommended plan

```
200 messy messages  →  1 structured plan + list of who still needs to respond
```

---

### 🔒 Bonus: Privacy-Aware Budgets

Members enter their **real max budget privately**. The engine uses it to compute a fit score, but the group only sees *"Fits everyone's budget"*, never *"Aman can only afford ₹500"*. This removes social awkwardness and leads to more honest inputs.

---

## 7. System Architecture

```
┌────────────────┐     ┌────────────────┐
│ Flutter App    │     │ Next.js Web    │
│ (Android/iOS)  │     │ (Organizer UI) │
└───────┬────────┘     └───────┬────────┘
        └──────────┬───────────┘
                   ▼
        ┌─────────────────────┐
        │   API Gateway /     │
        │   Backend Service   │
        └─────────┬───────────┘
   ┌──────────────┼───────────────────┬───────────────┐
   ▼              ▼                   ▼               ▼
┌─────────┐  ┌───────────────┐  ┌──────────────┐  ┌──────────────┐
│ Auth &  │  │ AI Layer      │  │ Decision     │  │ Payments &   │
│ Groups  │  │ (LLM parsing, │  │ Engine       │  │ Notifications│
│ Service │  │ chat import)  │  │ (Scoring,    │  │ (UPI, Push)  │
│         │  │               │  │ Deadlock,    │  │              │
│         │  │               │  │ What-if)     │  │              │
└────┬────┘  └───────┬───────┘  └──────┬───────┘  └──────────────┘
     └───────────────┴─────────────────┘
                     ▼
              ┌─────────────┐
              │ Database    │
              └─────────────┘
```

### Suggested Tech Stack

| Layer | Choice |
|---|---|
| Mobile | Flutter (Dart) |
| Web | Next.js (React, TypeScript, Tailwind CSS) |
| Backend | Node.js / Next.js API routes (or FastAPI for the engine) |
| Database & Realtime | PostgreSQL / Supabase (live vote and plan updates) |
| AI | LLM API for constraint extraction, chat parsing and explanations |
| Decision Engine | Deterministic scoring + combinatorial search (kept separate from the LLM so results are reproducible and explainable) |
| Payments | UPI deep links (GPay / PhonePe / Paytm intents) |
| Notifications | Firebase Cloud Messaging + email |

> **Design principle:** The LLM *understands* language; a deterministic engine *decides*. This keeps recommendations explainable, consistent, and free of hallucinated math.

---

## 8. Data Model (Simplified)

```
User         (id, name, phone, avatar)
Group        (id, name, members[])
Event        (id, group_id, status: draft|voting|locked|completed)
Constraint   (id, user_id, event_id, type, value, hard|soft, source_text)
Idea         (id, event_id, title, category, est_cost, location, duration)
Availability (id, user_id, event_id, slot_start, slot_end)
Vote         (id, user_id, idea_id, rank)
Plan         (id, event_id, idea_id, datetime, cost_per_head, fit_score, explanation)
RSVP         (id, user_id, plan_id, status: in|maybe|out)
Payment      (id, user_id, plan_id, amount, status)
```

---

## 9. Why We Are Different

| Existing Tools (WhatsApp polls, Doodle, Splitwise) | Our Platform |
|---|---|
| Count votes | **Computes the best compromise** |
| Separate tools for scheduling, voting and payments | **One unified flow: Idea → Payment** |
| Organizer interprets results | **AI explains the decision** |
| Ties require manual resolution | **Deadlock Resolver generates new options** |
| Rigid forms | **Natural-language input & WhatsApp import** |
| Static results | **Interactive What-If simulation** |
| Budgets exposed publicly | **Privacy-aware budget matching** |

---

## 10. Impact

- ⏱️ **Cuts planning time** from days of back-and-forth to minutes
- 🤝 **Fairer outcomes**: quiet voices and tight budgets are respected
- ✅ **Higher turnout** through explicit commitment and payment tracking
- 😌 **Relieves the organizer** from being the group's unpaid project manager
- 🔍 **Transparent decisions** reduce resentment and arguments

---


## 13. Conclusion

> Friends shouldn't need a project manager to have fun together.

We replace endless chat threads with a single intelligent flow:

```
Ideas → Preferences → Compare → Agreement → Commitment → Final Plan
```

This is not a polling tool; it is a **Group Decision Engine** that listens, computes, explains, compromises and locks the plan, so people can spend their energy on the event itself.
