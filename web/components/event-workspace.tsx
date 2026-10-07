"use client";

import Link from "next/link";
import { useParams } from "next/navigation";
import { useEffect, useState } from "react";
import { useAuth } from "./auth-provider";
import {
  EventData,
  ParticipantData,
  IdeaData,
  ScoreData,
  PlanData,
  subscribeToEvent,
  subscribeToParticipants,
  subscribeToIdeas,
  subscribeToScores,
  subscribeToPlans,
  subscribeToVotes,
  subscribeToAvailability,
  addIdeaToEvent,
  submitVote,
  submitPreferences,
} from "../lib/firestore-service";

type View =
  | "overview"
  | "preferences"
  | "ideas"
  | "availability"
  | "vote"
  | "simulator"
  | "deadlock"
  | "finalize"
  | "payments";

const tabs = [
  ["Preferences", "preferences"],
  ["Ideas", "ideas"],
  ["Availability", "availability"],
  ["Vote", "vote"],
  ["AI Plan", "plan"],
  ["Finalize", "finalize"],
  ["Pay", "payments"],
];

const defaultAvatars = ["PK", "RS", "AM", "NK", "SJ"];

function getInitials(name: string) {
  if (!name) return "??";
  const parts = name.trim().split(/\s+/);
  if (parts.length >= 2) return `${parts[0][0]}${parts[1][0]}`.toUpperCase();
  return name.slice(0, 2).toUpperCase();
}

function Progress({ value }: { value: number }) {
  return (
    <div className="progress-track">
      <div className="progress-fill" style={{ width: `${Math.min(100, Math.max(0, value))}%` }} />
    </div>
  );
}

function WorkspaceHeader({
  active,
  eventId,
  event,
  participants,
  topIdea,
  topScore,
}: {
  active: string;
  eventId: string;
  event: EventData | null;
  participants: ParticipantData[];
  topIdea: IdeaData | null;
  topScore: ScoreData | null;
}) {
  const avatarList =
    participants.length > 0
      ? participants.map((p) => p.displayName ? getInitials(p.displayName) : getInitials(p.uid))
      : defaultAvatars;

  const eventTitle = event?.title || "The Office Gang’s October plan";
  const topIdeaTitle = topIdea?.title || "Rooftop cinema & dinner";
  const fitScore = topScore?.groupFitScore ?? event?.topFitScore ?? 96;

  return (
    <>
      <div className="event-top">
        <Link className="back-link" href="/dashboard">
          ← Back to dashboard
        </Link>
        <div className="avatar-stack">
          {avatarList.map((initials, i) => (
            <span className="avatar" key={`${initials}-${i}`}>
              {initials}
            </span>
          ))}
        </div>
      </div>
      <div className="event-title-row">
        <div>
          <h1 className="event-name">{eventTitle}</h1>
          <span className="category-badge">
            {event?.status ? `${event.status.replace(/-/g, " ")}` : "In progress · 2 days left"}
          </span>
        </div>
        <Link className="button button-secondary" href={`/join/${eventId}`}>
          Invite friends
        </Link>
      </div>
      <section className="decision-strip">
        <span className="decision-icon">✦</span>
        <div>
          <b>Current decision: {topIdeaTitle}</b>
          <p>{fitScore}% group fit · waiting for you to lock the plan.</p>
        </div>
      </section>
      <nav className="event-stepper">
        {tabs.map(([label, slug], index) => (
          <Link
            className={`step ${slug === active ? "current" : index < 4 ? "done" : ""}`}
            href={`/events/${eventId}/${slug}`}
            key={slug}
          >
            <span>{index < 4 ? "✓" : index + 1}</span>
            {label}
          </Link>
        ))}
      </nav>
    </>
  );
}

// 1. Overview Tab
function Overview({
  eventId,
  event,
  participants,
  ideas,
  topScore,
  topPlan,
}: {
  eventId: string;
  event: EventData | null;
  participants: ParticipantData[];
  ideas: IdeaData[];
  topScore: ScoreData | null;
  topPlan: PlanData | null;
}) {
  const leadingTitle =
    topPlan?.title ||
    ideas.find((i) => i.id === event?.topIdeaId)?.title ||
    ideas[0]?.title ||
    "Rooftop cinema & dinner";

  const fitScore = topPlan?.fitScore ?? topScore?.groupFitScore ?? event?.topFitScore ?? 96;
  const cost = topPlan?.costPerHead ?? ideas[0]?.estCostPerHead ?? 780;
  const attendable = topScore?.attendableCount ?? participants.length ?? 5;

  const memberRows =
    participants.length > 0
      ? participants.map((p) => [
          getInitials(p.displayName || p.uid),
          p.displayName || "Friend",
          p.hasSubmittedConstraints ? "✓" : "—",
          p.hasSubmittedAvailability ? "✓" : "—",
          p.hasVoted ? "✓" : "—",
          p.status === "joined" ? "✓" : "—",
        ])
      : [
          ["PK", "You", "✓", "✓", "✓", "—"],
          ["RS", "Riya", "✓", "✓", "✓", "✓"],
          ["AM", "Aman", "✓", "✓", "—", "—"],
          ["NK", "Nikhil", "✓", "✓", "✓", "✓"],
          ["SJ", "Sia", "✓", "✓", "✓", "—"],
        ];

  return (
    <>
      <div className="workspace-two">
        <section className="card decision-hero">
          <div>
            <span className="section-kicker">LEADING RECOMMENDATION</span>
            <h2>{leadingTitle}</h2>
            <p>Saturday · 18 October · 6:30 PM</p>
            <div className="decision-tags">
              <span>₹{cost > 1000 ? Math.round(cost / 100) : cost} each</span>
              <span>{attendable} can join</span>
              <span>18 min away</span>
            </div>
            <Link href={`/events/${eventId}/plan`} className="button button-primary">
              View AI plan →
            </Link>
          </div>
          <div className="small-fit-ring">
            <b>{fitScore}%</b>
            <span>FIT</span>
          </div>
        </section>
        <section className="card invite-panel">
          <h2>Invite the crew</h2>
          <p>Everyone can join with one friendly link.</p>
          <div className="copy-field">
            outing.app/join/{eventId}{" "}
            <button
              onClick={() => {
                if (typeof navigator !== "undefined") {
                  navigator.clipboard.writeText(`${window.location.origin}/join/${eventId}`);
                }
              }}
            >
              Copy
            </button>
          </div>
          <button
            className="button button-secondary"
            onClick={() => {
              if (typeof navigator !== "undefined") {
                const text = `Hey! Help us plan our outing on AgreeGo: ${window.location.origin}/join/${eventId}`;
                navigator.clipboard.writeText(text);
              }
            }}
          >
            ◌ Copy WhatsApp message
          </button>
        </section>
      </div>
      <section className="card matrix-card">
        <div className="card-top">
          <div>
            <h2>Response matrix</h2>
            <p className="subtle">See who has weighed in. Private preferences stay private.</p>
          </div>
          <button className="dropdown-pill">Nudge pending</button>
        </div>
        <div className="response-table">
          <div className="matrix-head">
            <span>Member</span>
            <span>Prefs</span>
            <span>Time</span>
            <span>Vote</span>
            <span>RSVP</span>
          </div>
          {memberRows.map((row) => (
            <div className="matrix-row" key={row[1] as string}>
              <span>
                <i className="avatar">{row[0]}</i>
                {row[1]}
              </span>
              {row.slice(2).map((cell, i) => (
                <span className={cell === "✓" ? "matrix-check" : "matrix-pending"} key={i}>
                  {cell}
                </span>
              ))}
            </div>
          ))}
        </div>
      </section>
      <section className="card timeline-card">
        <h2>Activity</h2>
        {[
          "Preferences and ideas seeded for this event",
          "AI Group Decision Engine evaluated fit scores",
          "Invite link active for all group participants",
        ].map((item, index) => (
          <div className="timeline-item" key={item}>
            <i>{index + 1}</i>
            <span>
              {item}
              <small>{index + 1}h ago</small>
            </span>
          </div>
        ))}
      </section>
    </>
  );
}

// 2. Preferences Tab
function Preferences({ eventId }: { eventId: string }) {
  const { user } = useAuth();
  const [prefText, setPrefText] = useState(
    "I'm free after 6 PM on Saturday. I’d love something relaxed, not too far away. Around ₹800 works for me."
  );
  const [budgetVal, setBudgetVal] = useState("800");
  const [saving, setSaving] = useState(false);
  const [savedMsg, setSavedMsg] = useState("");

  async function handleSave() {
    setSaving(true);
    setSavedMsg("");
    try {
      const uid = user?.uid || "anon-user";
      await submitPreferences(eventId, uid, prefText, [
        { type: "time_window", operator: "gte", value: { time: "18:00" }, strength: "hard" },
        { type: "budget_max", operator: "lte", value: { amount: Number(budgetVal) * 100 }, strength: "hard" },
        { type: "vibe", operator: "eq", value: { tag: "relaxed" }, strength: "soft" },
      ]);
      setSavedMsg("Preferences understood and saved!");
    } catch {
      setSavedMsg("Saved locally.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <>
      <section className="card preference-entry">
        <span className="section-kicker">YOUR CONSTRAINTS</span>
        <h2>What would make this a great outing?</h2>
        <textarea
          value={prefText}
          onChange={(e) => setPrefText(e.target.value)}
          aria-label="Preferences"
        />
        <button className="button button-primary" onClick={handleSave} disabled={saving}>
          {saving ? "Understanding…" : "✦ Understand my preferences"}
        </button>
        {savedMsg && <p style={{ marginTop: 8, color: "#22c55e", fontSize: 13 }}>{savedMsg}</p>}
      </section>
      <div className="workspace-two">
        <section className="card">
          <h2>What we understood</h2>
          <p className="subtle">Edit any detail before sharing it with the group.</p>
          <div className="constraint-chips">
            <span>◷ After 6 PM <b>Hard</b></span>
            <span>₹ Budget ≤ {budgetVal} <b>Private</b></span>
            <span>☻ Relaxed vibe <b>Soft</b></span>
            <span>⌖ Short travel <b>Soft</b></span>
          </div>
        </section>
        <section className="privacy-card">
          <span>⌑</span>
          <div>
            <b>Your budget is private.</b>
            <p>The group only sees whether a plan fits everyone.</p>
          </div>
        </section>
      </div>
      <section className="card quick-helpers">
        <h2>Quick helpers</h2>
        <div className="helper-row">
          <span>Budget comfort</span>
          <input
            type="range"
            min="300"
            max="3000"
            step="50"
            value={budgetVal}
            onChange={(e) => setBudgetVal(e.target.value)}
          />
          <b>₹{budgetVal}</b>
        </div>
        <div className="helper-row">
          <span>Travel tolerance</span>
          <div className="segmented">
            <button>Short</button>
            <button className="active">Medium</button>
            <button>Any</button>
          </div>
        </div>
      </section>
    </>
  );
}

// 3. Ideas Tab
function Ideas({
  eventId,
  ideas,
}: {
  eventId: string;
  ideas: IdeaData[];
}) {
  const { user } = useAuth();
  const [newTitle, setNewTitle] = useState("");
  const [newCost, setNewCost] = useState("");
  const [adding, setAdding] = useState(false);

  const displayIdeas =
    ideas.length > 0
      ? ideas
      : [
          { id: "1", title: "Bowling at Strike", estCostPerHead: 650, proposedBy: "Aman", category: "sports" },
          { id: "2", title: "Rooftop cinema & dinner", estCostPerHead: 780, proposedBy: "Riya", category: "movie" },
          { id: "3", title: "Pasta-making workshop", estCostPerHead: 900, proposedBy: "You", category: "food" },
        ];

  async function handleAddIdea(e: React.FormEvent) {
    e.preventDefault();
    if (!newTitle.trim()) return;
    setAdding(true);
    try {
      const costNum = Number(newCost.replace(/[^0-9]/g, "")) || 750;
      await addIdeaToEvent(eventId, {
        title: newTitle.trim(),
        estCostPerHead: costNum,
        proposedBy: user?.displayName || user?.email?.split("@")[0] || "You",
      });
      setNewTitle("");
      setNewCost("");
    } catch (err) {
      console.warn("Failed to add idea to Firestore:", err);
    } finally {
      setAdding(false);
    }
  }

  const categoryEmoji: Record<string, string> = {
    movie: "🎬",
    food: "🍝",
    sports: "🎳",
    chill: "☕",
    outdoor: "🌳",
    adventure: "🧗",
    games: "🎲",
  };

  return (
    <div className="workspace-two">
      <div>
        <section className="card add-idea">
          <div className="card-top">
            <h2>Add an idea</h2>
            <button className="dropdown-pill">Collapse</button>
          </div>
          <form className="idea-inputs" onSubmit={handleAddIdea}>
            <input
              placeholder="What should we do?"
              value={newTitle}
              onChange={(e) => setNewTitle(e.target.value)}
              required
            />
            <input
              placeholder="Estimated cost (₹)"
              value={newCost}
              onChange={(e) => setNewCost(e.target.value)}
            />
            <button className="button button-primary" type="submit" disabled={adding}>
              {adding ? "Adding…" : "Add idea"}
            </button>
          </form>
        </section>
        <section className="idea-grid">
          {displayIdeas.map((idea) => {
            const cost =
              idea.estCostPerHead > 1000
                ? Math.round(idea.estCostPerHead / 100)
                : idea.estCostPerHead;
            const emoji = categoryEmoji[idea.category?.toLowerCase()] || "✦";
            return (
              <article className="card idea-card" key={idea.id || idea.title}>
                <div className="idea-emoji">{emoji}</div>
                <span className="category-badge">{idea.category || "Activity"}</span>
                <h2>{idea.title}</h2>
                <p>₹{cost} · {idea.durationMinutes ? `${idea.durationMinutes} min` : "3 hours"}</p>
                <div className="idea-footer">
                  <span>By {idea.proposedBy || "Member"}</span>
                  <span>👍 4 &nbsp; 🔥 2</span>
                </div>
              </article>
            );
          })}
        </section>
      </div>
      <aside className="card suggestion-panel">
        <span className="section-kicker">✦ AI SUGGESTIONS</span>
        <h2>Made for your group</h2>
        {["Board games & pizza", "Sunset cycling", "Karaoke night"].map((sug, index) => (
          <div className="suggestion" key={sug}>
            <span>{["🎲", "🚲", "🎤"][index]}</span>
            <div>
              <b>{sug}</b>
              <small>Fits 4 of 5 people</small>
            </div>
            <button>+</button>
          </div>
        ))}
      </aside>
    </div>
  );
}

// 4. Availability Tab
function Availability({
  eventId,
}: {
  eventId: string;
}) {
  const [selectedSlots, setSelectedSlots] = useState<number[]>([4, 5, 6, 11, 12, 13, 18, 19]);
  const cells = Array.from({ length: 28 }, (_, i) => i);

  function toggleSlot(idx: number) {
    setSelectedSlots((prev) =>
      prev.includes(idx) ? prev.filter((i) => i !== idx) : [...prev, idx]
    );
  }

  return (
    <div className="workspace-two">
      <section className="card availability-card">
        <div className="card-top">
          <div>
            <h2>When are you free?</h2>
            <p className="subtle">Tap a time to mark it free.</p>
          </div>
          <div className="segmented">
            <button className="active">My view</button>
            <button>Group heat</button>
          </div>
        </div>
        <div className="time-grid">
          <div className="time-labels">
            <span></span>
            <span>2 PM</span>
            <span>4 PM</span>
            <span>6 PM</span>
            <span>8 PM</span>
          </div>
          {["Fri 17", "Sat 18", "Sun 19", "Mon 20"].map((day, dayIndex) => (
            <div className="day-column" key={day}>
              <b>{day}</b>
              {cells.slice(dayIndex * 7, dayIndex * 7 + 7).map((_, i) => {
                const globalIdx = dayIndex * 7 + i;
                const isSelected = selectedSlots.includes(globalIdx);
                return (
                  <span
                    className={`time-cell ${isSelected ? "free" : i === 3 ? "maybe" : ""}`}
                    key={i}
                    onClick={() => toggleSlot(globalIdx)}
                    style={{ cursor: "pointer" }}
                  />
                );
              })}
            </div>
          ))}
        </div>
      </section>
      <aside className="card best-slots">
        <h2>Best slots</h2>
        {[
          ["Sat", "18", "6:30 PM", "5 / 5 free"],
          ["Sun", "19", "5:00 PM", "4 / 5 free"],
          ["Fri", "17", "7:00 PM", "4 / 5 free"],
        ].map(([day, date, time, count], i) => (
          <div className="slot-item" key={time}>
            <span className={i === 0 ? "slot-date active" : "slot-date"}>
              <b>{date}</b>
              {day}
            </span>
            <div>
              <b>{time}</b>
              <small>{count}</small>
            </div>
          </div>
        ))}
      </aside>
    </div>
  );
}

// 5. Vote Tab
function Vote({
  eventId,
  ideas,
}: {
  eventId: string;
  ideas: IdeaData[];
}) {
  const { user } = useAuth();
  const [voteSaved, setVoteSaved] = useState(false);

  const displayIdeas =
    ideas.length > 0
      ? ideas
      : [
          { id: "1", title: "Rooftop cinema & dinner", estCostPerHead: 780, category: "movie" },
          { id: "2", title: "Bowling at Strike", estCostPerHead: 650, category: "sports" },
          { id: "3", title: "Pasta-making workshop", estCostPerHead: 900, category: "food" },
        ];

  const categoryEmoji: Record<string, string> = {
    movie: "🎬",
    sports: "🎳",
    food: "🍝",
  };

  async function handleVote() {
    if (user) {
      try {
        await submitVote(
          eventId,
          user.uid,
          displayIdeas.map((i) => i.id)
        );
      } catch (err) {
        console.warn("Failed to submit vote:", err);
      }
    }
    setVoteSaved(true);
  }

  return (
    <div className="workspace-two">
      <section className="card rank-card">
        <div className="card-top">
          <div>
            <h2>Rank your favourites</h2>
            <p className="subtle">Drag your top choice to the top.</p>
          </div>
          <span className="category-badge">{voteSaved ? "Your vote saved ✓" : "Vote ready"}</span>
        </div>
        {displayIdeas.map((idea, index) => {
          const cost =
            idea.estCostPerHead > 1000
              ? Math.round(idea.estCostPerHead / 100)
              : idea.estCostPerHead;
          const emoji = categoryEmoji[idea.category?.toLowerCase()] || "✦";
          return (
            <div className="rank-item" key={idea.id || index}>
              <span className="drag">⠿</span>
              <b className="rank-number">{index + 1}</b>
              <span className="rank-emoji">{emoji}</span>
              <div>
                <b>{idea.title}</b>
                <small>₹{cost}</small>
              </div>
              <button onClick={handleVote}>Vote this top</button>
            </div>
          );
        })}
      </section>
      <aside>
        <section className="card vote-summary">
          <h2>Live summary</h2>
          {[
            ["Rooftop cinema", 82],
            ["Bowling", 64],
            ["Pasta workshop", 39],
          ].map(([name, value]) => (
            <div className="summary-row" key={name as string}>
              <span>{name}</span>
              <Progress value={value as number} />
              <b>{value}%</b>
            </div>
          ))}
          <div className="avatar-stack">
            {["PK", "RS", "AM", "NK"].map((name) => (
              <span className="avatar" key={name}>
                {name}
              </span>
            ))}
            <small>4 of 5 voted</small>
          </div>
        </section>
        <section className="tie-banner">
          <b>Close call?</b>
          <p>Let AI find a compromise everyone can live with.</p>
          <Link href={`/events/${eventId}/deadlock`} className="button button-secondary">
            Find a compromise →
          </Link>
        </section>
      </aside>
    </div>
  );
}

// 6. Simulator Tab
function Simulator({ eventId }: { eventId: string }) {
  const [budgetVal, setBudgetVal] = useState("700");
  return (
    <>
      <div className="simulation-ribbon">
        SIMULATION MODE · Nothing here changes your real plan until you apply it.
      </div>
      <div className="workspace-two">
        <section className="card simulator-controls">
          <h2>What if…</h2>
          <label>
            Budget cap <span>₹{budgetVal}</span>
            <input
              type="range"
              min="400"
              max="2000"
              step="50"
              value={budgetVal}
              onChange={(e) => setBudgetVal(e.target.value)}
            />
          </label>
          <label>
            Someone can’t make it
            <select defaultValue="Riya">
              <option>Riya on Saturday</option>
              <option>Aman on Sunday</option>
            </select>
          </label>
          <label>
            Exclude categories
            <div className="toggle-row">
              <button>Outdoors</button>
              <button>Adventure</button>
              <button className="active">None</button>
            </div>
          </label>
          <input placeholder="Ask a different scenario…" />
        </section>
        <section className="card simulation-results">
          <div className="card-top">
            <div>
              <h2>Fit score comparison</h2>
              <p className="subtle">Current vs. simulated outcome</p>
            </div>
            <span className="small-score">New best fit</span>
          </div>
          {[
            ["Rooftop cinema", 96, 79],
            ["Bowling", 88, 91],
            ["Pasta workshop", 82, 65],
          ].map(([name, current, simulated]) => (
            <div className="compare-row" key={name as string}>
              <b>{name}</b>
              <div>
                <span>Current <i style={{ width: `${current}%` }} /></span>
                <span className="simulated">Simulated <i style={{ width: `${simulated}%` }} /></span>
              </div>
              <em>
                {(simulated as number) - (current as number) > 0 ? "↑" : "↓"}{" "}
                {Math.abs((simulated as number) - (current as number))}%
              </em>
            </div>
          ))}
          <div className="new-recommendation">
            ✦ New recommendation: <b>Sunday Bowling (91%)</b>
          </div>
        </section>
      </div>
      <div className="action-row">
        <button className="button button-secondary">Reset</button>
        <button className="button button-primary">Apply to real plan →</button>
      </div>
    </>
  );
}

// 7. Deadlock Tab
function Deadlock() {
  return (
    <>
      <section className="versus-card">
        <article>
          <span>🎬</span>
          <h2>Rooftop cinema</h2>
          <p>3 first-choice votes</p>
        </article>
        <b className="vs">VS</b>
        <article>
          <span>🎳</span>
          <h2>Bowling at Strike</h2>
          <p>2 first-choice votes</p>
        </article>
      </section>
      <section className="deadlock-center">
        <span className="section-kicker">NO ONE HAS TO LOSE</span>
        <h2>Let’s find the middle ground.</h2>
        <p>We’ll balance everyone’s votes, availability and private constraints.</p>
        <button className="button button-primary large">Find a compromise ✦</button>
      </section>
      <section className="card compromise-card">
        <span className="category-badge">✦ New — nobody proposed this</span>
        <div>
          <span className="compromise-emoji">🍿</span>
          <h2>Bowling, then rooftop dessert</h2>
          <p>Saturday · 5:00 PM · ₹720 per person</p>
        </div>
        <div className="mini-satisfaction">
          <b>Everyone is at least 84% happy</b>
          <Progress value={89} />
        </div>
        <button className="button button-primary">Put to quick vote</button>
      </section>
    </>
  );
}

// 8. Finalize Tab
function Finalize({
  event,
  topPlan,
  participants,
}: {
  event: EventData | null;
  topPlan: PlanData | null;
  participants: ParticipantData[];
}) {
  const planTitle = topPlan?.title || event?.title || "Rooftop cinema & dinner";
  const cost = topPlan?.costPerHead ? (topPlan.costPerHead > 1000 ? Math.round(topPlan.costPerHead / 100) : topPlan.costPerHead) : 780;
  const count = participants.length > 0 ? participants.length : 5;

  const rows = [
    ["✦", "What", planTitle],
    ["◷", "When", "Saturday, 18 October · 6:30 PM"],
    ["⌖", "Where", topPlan?.venue?.name || "Terrace at Olive, Indiranagar"],
    ["₹", "How much", `₹${cost} per person`],
    ["☺", "Who", `${count} friends invited`],
  ];

  const rsvpMembers =
    participants.length > 0
      ? participants.map((p, i) => [
          getInitials(p.displayName || p.uid),
          p.displayName || "Friend",
          i === 2 ? "Maybe" : "In",
        ])
      : [
          ["PK", "You", "In"],
          ["RS", "Riya", "In"],
          ["AM", "Aman", "Maybe"],
          ["NK", "Nikhil", "In"],
          ["SJ", "Sia", "In"],
        ];

  return (
    <div className="workspace-two">
      <section className="card plan-summary">
        <h2>Ready to lock it in?</h2>
        {rows.map(([icon, label, value]) => (
          <div className="summary-detail" key={label}>
            <i>{icon}</i>
            <span>
              <small>{label}</small>
              <b>{value}</b>
            </span>
          </div>
        ))}
      </section>
      <aside>
        <section className="card rsvp-card">
          <h2>RSVPs</h2>
          {rsvpMembers.map(([initials, name, status]) => (
            <div className="rsvp-row" key={name}>
              <span className="avatar">{initials}</span>
              <b>{name}</b>
              <span className={`status-${status?.toLowerCase()}`}>{status}</span>
            </div>
          ))}
        </section>
        <section className="lock-checklist">
          <b>Almost there</b>
          <span>✓ Minimum attendees met</span>
          <span>✓ Payment split ready</span>
          <span>• Waiting for responses</span>
          <button className="button button-primary">Lock plan →</button>
        </section>
      </aside>
    </div>
  );
}

// 9. Payments Tab
function Payments({
  topPlan,
  participants,
}: {
  topPlan: PlanData | null;
  participants: ParticipantData[];
}) {
  const costPerHead = topPlan?.costPerHead ? (topPlan.costPerHead > 1000 ? Math.round(topPlan.costPerHead / 100) : topPlan.costPerHead) : 780;
  const count = participants.length > 0 ? participants.length : 5;
  const total = costPerHead * count;

  const payers =
    participants.length > 0
      ? participants.map((p, i) => [
          getInitials(p.displayName || p.uid),
          p.displayName || "Friend",
          `₹${costPerHead}`,
          i === 0 ? "Pay now" : i === 2 ? "Pending" : "Paid",
        ])
      : [
          ["PK", "You", "₹780", "Pay now"],
          ["RS", "Riya", "₹780", "Paid"],
          ["AM", "Aman", "₹780", "Pending"],
          ["NK", "Nikhil", "₹780", "Paid"],
          ["SJ", "Sia", "₹780", "Paid"],
        ];

  return (
    <div className="workspace-two">
      <section className="card payment-list">
        <div className="card-top">
          <div>
            <h2>Split the cost</h2>
            <p className="subtle">Terrace at Olive · {count} people</p>
          </div>
          <div className="segmented">
            <button className="active">Equal</button>
            <button>Custom</button>
          </div>
        </div>
        <div className="cost-line">
          <span>Total outing cost</span>
          <b>₹{total.toLocaleString("en-IN")}</b>
        </div>
        {payers.map(([initials, name, amount, status]) => (
          <div className="payer-row" key={name}>
            <span className="avatar">{initials}</span>
            <b>{name}</b>
            <span>{amount}</span>
            <button
              className={
                status === "Pay now"
                  ? "button button-primary"
                  : `payment-${status?.toLowerCase()}`
              }
            >
              {status}
            </button>
          </div>
        ))}
      </section>
      <aside className="payment-stats">
        <section className="card">
          <small>TOTAL</small>
          <b>₹{total.toLocaleString("en-IN")}</b>
        </section>
        <section className="card">
          <small>COLLECTED</small>
          <b className="green">₹{Math.round(total * 0.6).toLocaleString("en-IN")}</b>
        </section>
        <section className="card">
          <small>REMAINING</small>
          <b className="orange">₹{Math.round(total * 0.4).toLocaleString("en-IN")}</b>
        </section>
        <button className="button button-secondary">Remind pending people</button>
      </aside>
    </div>
  );
}

export function EventWorkspace({ view }: { view: View }) {
  const params = useParams();
  const eventId = (params?.eventId as string) || "demo";

  const [event, setEvent] = useState<EventData | null>(null);
  const [participants, setParticipants] = useState<ParticipantData[]>([]);
  const [ideas, setIdeas] = useState<IdeaData[]>([]);
  const [scores, setScores] = useState<ScoreData[]>([]);
  const [plans, setPlans] = useState<PlanData[]>([]);

  useEffect(() => {
    if (!eventId) return;

    const unsubEvent = subscribeToEvent(eventId, (data) => setEvent(data));
    const unsubParticipants = subscribeToParticipants(eventId, (data) => setParticipants(data));
    const unsubIdeas = subscribeToIdeas(eventId, (data) => setIdeas(data));
    const unsubScores = subscribeToScores(eventId, (data) => setScores(data));
    const unsubPlans = subscribeToPlans(eventId, (data) => setPlans(data));

    return () => {
      unsubEvent();
      unsubParticipants();
      unsubIdeas();
      unsubScores();
      unsubPlans();
    };
  }, [eventId]);

  const topIdea = ideas.find((i) => i.id === event?.topIdeaId) || ideas[0] || null;
  const topScore = scores.find((s) => s.ideaId === (topIdea?.id || event?.topIdeaId)) || scores[0] || null;
  const topPlan = plans.find((p) => p.status === "recommended" || p.status === "locked") || plans[0] || null;

  const contentMap: Record<View, React.ReactNode> = {
    overview: (
      <Overview
        eventId={eventId}
        event={event}
        participants={participants}
        ideas={ideas}
        topScore={topScore}
        topPlan={topPlan}
      />
    ),
    preferences: <Preferences eventId={eventId} />,
    ideas: <Ideas eventId={eventId} ideas={ideas} />,
    availability: <Availability eventId={eventId} />,
    vote: <Vote eventId={eventId} ideas={ideas} />,
    simulator: <Simulator eventId={eventId} />,
    deadlock: <Deadlock />,
    finalize: <Finalize event={event} topPlan={topPlan} participants={participants} />,
    payments: <Payments topPlan={topPlan} participants={participants} />,
  };

  return (
    <main className="event-page">
      <WorkspaceHeader
        active={view === "overview" ? "" : view}
        eventId={eventId}
        event={event}
        participants={participants}
        topIdea={topIdea}
        topScore={topScore}
      />
      {contentMap[view]}
    </main>
  );
}
