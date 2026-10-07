"use client";

import Link from "next/link";
import { useParams } from "next/navigation";
import { addDoc, collection, doc, onSnapshot, serverTimestamp, setDoc, Timestamp, updateDoc } from "firebase/firestore";
import { FormEvent, useEffect, useState } from "react";
import { AppShell, AppHeader } from "./app-shell";
import { useAuth } from "./auth-provider";
import { db } from "../lib/firebase";
import { subscribeToEvent, type OutingEvent } from "../lib/firestore-data";
import { PaymentDetail, type PaymentPlan } from "./payment-content";

type View = "overview" | "preferences" | "ideas" | "availability" | "vote" | "plan" | "simulator" | "deadlock" | "finalize" | "payments";
type Row = { id: string; [key: string]: unknown };
const tabs: Array<[string, string]> = [["Overview", ""], ["Preferences", "preferences"], ["Ideas", "ideas"], ["Availability", "availability"], ["Vote", "vote"], ["Plan", "plan"], ["Finalize", "finalize"], ["Payments", "payments"]];

function EventWorkspaceContent({ view }: { view: View }) {
  const { eventId } = useParams<{ eventId: string }>();
  const { user } = useAuth();
  const [event, setEvent] = useState<OutingEvent | null>(null);
  const [ideas, setIdeas] = useState<Row[]>([]);
  const [participants, setParticipants] = useState<Row[]>([]);
  const [plans, setPlans] = useState<PaymentPlan[]>([]);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const [saving, setSaving] = useState(false);
  const [ideaTitle, setIdeaTitle] = useState("");
  const [ideaCost, setIdeaCost] = useState("");
  const [constraintText, setConstraintText] = useState("");
  const [freeFrom, setFreeFrom] = useState("");
  const [freeUntil, setFreeUntil] = useState("");
  const [ranked, setRanked] = useState<string[]>([]);

  useEffect(() => subscribeToEvent(eventId, setEvent, () => setError("Couldn’t load this event.")), [eventId]);
  useEffect(() => onSnapshot(collection(db, "events", eventId, "ideas"), (snapshot) => setIdeas(snapshot.docs.map((item) => ({ id: item.id, ...item.data() }))), () => setError("Couldn’t load event ideas.")), [eventId]);
  useEffect(() => onSnapshot(collection(db, "events", eventId, "participants"), (snapshot) => setParticipants(snapshot.docs.map((item) => ({ id: item.id, ...item.data() }))), () => setError("Couldn’t load event participants.")), [eventId]);
  useEffect(() => onSnapshot(collection(db, "events", eventId, "plans"), (snapshot) => setPlans(snapshot.docs.map((item) => ({ id: item.id, ...item.data() } as PaymentPlan))), () => setError("Couldn’t load event plans.")), [eventId]);

  async function submitIdea(formEvent: FormEvent<HTMLFormElement>) {
    formEvent.preventDefault();
    if (!user || !ideaTitle.trim()) return;
    setSaving(true); setError(""); setNotice("");
    try {
      await addDoc(collection(db, "events", eventId, "ideas"), {
        title: ideaTitle.trim(), description: null, category: "other", tags: [], isIndoor: null,
        estCostPerHead: Math.round(Number(ideaCost || 0) * 100), estCostMin: null, estCostMax: null,
        durationMinutes: null, location: { name: null, address: null, geo: null, placeId: null }, suggestedSlots: [],
        proposedBy: user.uid, source: "member", compositeOf: null, createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
      });
      setIdeaTitle(""); setIdeaCost(""); setNotice("Idea added.");
    } catch { setError("Couldn’t add this idea. Check your Firestore rules."); }
    finally { setSaving(false); }
  }

  async function submitConstraint(formEvent: FormEvent<HTMLFormElement>) {
    formEvent.preventDefault();
    if (!user || !constraintText.trim()) return;
    setSaving(true); setError(""); setNotice("");
    try {
      await addDoc(collection(db, "events", eventId, "constraints"), {
        userId: user.uid, type: "custom", operator: "eq", value: { text: constraintText.trim() },
        strength: "soft", sourceText: constraintText.trim(), source: "manual", confidence: null,
        visibility: "private", isActive: true, createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
      });
      await updateDoc(doc(db, "events", eventId, "participants", user.uid), { hasSubmittedConstraints: true, lastRespondedAt: serverTimestamp() });
      setConstraintText(""); setNotice("Your private preference was saved.");
    } catch { setError("Couldn’t save your preference. Check your Firestore rules."); }
    finally { setSaving(false); }
  }

  async function saveAvailability(formEvent: FormEvent<HTMLFormElement>) {
    formEvent.preventDefault();
    if (!user || !freeFrom || !freeUntil) return;
    setSaving(true); setError(""); setNotice("");
    try {
      await setDoc(doc(db, "events", eventId, "availability", user.uid), {
        userId: user.uid,
        slots: [{ start: Timestamp.fromDate(new Date(freeFrom)), end: Timestamp.fromDate(new Date(freeUntil)), level: "free" }],
        sourceText: null, source: "manual", createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
      }, { merge: true });
      await updateDoc(doc(db, "events", eventId, "participants", user.uid), { hasSubmittedAvailability: true, lastRespondedAt: serverTimestamp() });
      setNotice("Your availability was saved.");
    } catch { setError("Couldn’t save availability. Check your Firestore rules."); }
    finally { setSaving(false); }
  }

  async function saveVote() {
    if (!user || !ranked.length) return;
    setSaving(true); setError(""); setNotice("");
    try {
      await setDoc(doc(db, "events", eventId, "votes", user.uid), {
        userId: user.uid, rankedIdeaIds: ranked, vetoIdeaIds: [], createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
      }, { merge: true });
      await updateDoc(doc(db, "events", eventId, "participants", user.uid), { hasVoted: true, lastRespondedAt: serverTimestamp() });
      setNotice("Your ranking was saved.");
    } catch { setError("Couldn’t save your vote. Check your Firestore rules."); }
    finally { setSaving(false); }
  }

  if (!event) return <AppShell><AppHeader title="Event" subtitle={error || "Loading event…"} /><Link href="/events">← Your events</Link></AppShell>;
  const current = view === "overview" ? "" : view === "plan" ? "plan" : view;
  const paymentPlan = plans.find((plan) => plan.id === event.lockedPlanId) || plans.find((plan) => plan.status === "locked") || null;
  return <AppShell><AppHeader title={event.title} subtitle={`${event.status.replaceAll("_", " ")} · ${event.participantCount} participants`} />
    <div className="event-page"><div className="event-top"><Link className="back-link" href="/events">← Your events</Link><span>{event.currency}</span></div>
      <div className="event-title-row"><div><h1 className="event-name">{event.title}</h1><span className="category-badge">{event.status.replaceAll("_", " ")}</span></div><span className="subtle">{event.locationHint || "Location not set"}</span></div>
      <section className="decision-strip"><span className="decision-icon">✦</span><div><b>{event.topIdeaId ? "A leading idea is available" : "Your group is getting started"}</b><p>{event.topFitScore != null ? `${event.topFitScore}% group fit` : "Add ideas and responses. A recommendation appears when the planning engine is connected."}</p></div></section>
      <nav className="event-stepper">{tabs.map(([label, slug], index) => <Link className={`step ${slug === current ? "current" : ""}`} href={`/events/${eventId}${slug ? `/${slug}` : ""}`} key={label}><span>{index + 1}</span>{label}</Link>)}</nav>
      {error && <p className="form-error" role="alert">{error}</p>}{notice && <p className="subtle" role="status">{notice}</p>}
      {view === "overview" && <div className="workspace-two"><section className="card"><h2>Ideas</h2>{ideas.map((idea) => <article className="timeline-item" key={idea.id}><i>✦</i><span>{String(idea.title || "Untitled idea")}<small>{typeof idea.estCostPerHead === "number" ? `₹${(idea.estCostPerHead / 100).toFixed(0)} per person` : "Cost not set"}</small></span></article>)}{!ideas.length && <p className="subtle">No ideas yet. Add one for your group to consider.</p>}<Link href={`/events/${eventId}/ideas`} className="button button-secondary">Add an idea →</Link></section><section className="card"><h2>Participants</h2>{participants.map((person) => <div className="member-list-row" key={person.id}><span className="avatar">{String(person.displayName || "?").slice(0, 2).toUpperCase()}</span><b>{String(person.displayName || "Participant")}</b><span>{String(person.role || "participant")}</span></div>)}<p className="subtle">{participants.length} of {event.participantCount} participant records</p></section></div>}
      {view === "ideas" && <div className="workspace-two"><section className="card"><h2>Add an idea</h2><form className="settings-stack" onSubmit={submitIdea}><label>Activity<input required value={ideaTitle} onChange={(e) => setIdeaTitle(e.target.value)} placeholder="What could your group do?" /></label><label>Estimated cost per person (₹)<input min="0" type="number" value={ideaCost} onChange={(e) => setIdeaCost(e.target.value)} placeholder="Optional" /></label><button className="button button-primary" disabled={saving}>{saving ? "Saving…" : "Add idea"}</button></form></section><section className="card"><h2>Ideas ({ideas.length})</h2>{ideas.map((idea) => <div className="timeline-item" key={idea.id}><i>✦</i><span><b>{String(idea.title || "Untitled idea")}</b><small>{typeof idea.estCostPerHead === "number" ? `₹${(idea.estCostPerHead / 100).toFixed(0)} per person` : "Cost not set"}</small></span></div>)}{!ideas.length && <p className="subtle">Ideas from your group will appear here.</p>}</section></div>}
      {view === "preferences" && <section className="card preference-entry"><span className="section-kicker">PRIVATE TO YOU</span><h2>What would make this outing work for you?</h2><p className="subtle">This note is stored as a private constraint on this event.</p><form className="settings-stack" onSubmit={submitConstraint}><textarea required value={constraintText} onChange={(e) => setConstraintText(e.target.value)} placeholder="Share your budget, preferences, or other constraints…" aria-label="Your private preference"/><button className="button button-primary" disabled={saving}>{saving ? "Saving…" : "Save preference"}</button></form></section>}
      {view === "availability" && <section className="card availability-card"><h2>When are you free?</h2><p className="subtle">Add one availability window. Your group can compare submitted time slots.</p><form className="settings-stack" onSubmit={saveAvailability}><label>From<input required type="datetime-local" value={freeFrom} onChange={(e) => setFreeFrom(e.target.value)} /></label><label>Until<input required type="datetime-local" value={freeUntil} onChange={(e) => setFreeUntil(e.target.value)} /></label><button className="button button-primary" disabled={saving}>{saving ? "Saving…" : "Save availability"}</button></form></section>}
      {view === "vote" && <section className="card rank-card"><h2>Rank the ideas</h2><p className="subtle">Choose ideas in your preferred order.</p>{ideas.map((idea) => <label className="rank-item" key={idea.id}><input type="checkbox" checked={ranked.includes(idea.id)} onChange={(e) => setRanked((current) => e.target.checked ? [...current, idea.id] : current.filter((id) => id !== idea.id))} /><span className="rank-number">{ranked.indexOf(idea.id) + 1 || "–"}</span><span><b>{String(idea.title || "Untitled idea")}</b><small>{typeof idea.estCostPerHead === "number" ? `₹${(idea.estCostPerHead / 100).toFixed(0)} per person` : "Cost not set"}</small></span></label>)}{!ideas.length && <p className="subtle">Voting opens after your group adds ideas.</p>}<button className="button button-primary" disabled={saving || !ranked.length} onClick={() => void saveVote()}>{saving ? "Saving…" : "Save my ranking"}</button></section>}
      {view === "payments" && <PaymentDetail event={event} plan={paymentPlan} participants={participants} />}
      {["plan", "finalize", "simulator", "deadlock"].includes(view) && <section className="card"><span className="section-kicker">{view.toUpperCase()}</span><h2>{view === "plan" ? "Plan recommendation" : view === "finalize" ? "Finalize the plan" : view === "deadlock" ? "Resolve a tie" : "What-if planning"}</h2>{plans.length ? plans.map((plan) => <article className="timeline-item" key={plan.id}><i>✓</i><span><b>{String(plan.title || "Plan")}</b><small>{String(plan.status || "")}</small></span></article>) : <p className="subtle">There are no plans saved for this event yet. Plan recommendations and scenario analysis require the backend functions described in the Firestore schema.</p>}</section>}
    </div>
  </AppShell>;
}

export function EventWorkspace({ view }: { view: View }) {
  return <EventWorkspaceContent view={view} />;
}
