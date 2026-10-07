"use client";

import Link from "next/link";
import { useParams } from "next/navigation";
import { useEffect, useState } from "react";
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
} from "../../../../lib/firestore-service";

const steps = ["Preferences", "Ideas", "Availability", "Vote", "AI Plan", "Finalize", "Pay"];

function getInitials(name: string) {
  if (!name) return "??";
  const parts = name.trim().split(/\s+/);
  if (parts.length >= 2) return `${parts[0][0]}${parts[1][0]}`.toUpperCase();
  return name.slice(0, 2).toUpperCase();
}

export default function PlanPage() {
  const params = useParams();
  const eventId = (params?.eventId as string) || "demo";

  const [event, setEvent] = useState<EventData | null>(null);
  const [participants, setParticipants] = useState<ParticipantData[]>([]);
  const [ideas, setIdeas] = useState<IdeaData[]>([]);
  const [scores, setScores] = useState<ScoreData[]>([]);
  const [plans, setPlans] = useState<PlanData[]>([]);

  useEffect(() => {
    if (!eventId) return;

    const unsubEvent = subscribeToEvent(eventId, setEvent);
    const unsubParticipants = subscribeToParticipants(eventId, setParticipants);
    const unsubIdeas = subscribeToIdeas(eventId, setIdeas);
    const unsubScores = subscribeToScores(eventId, setScores);
    const unsubPlans = subscribeToPlans(eventId, setPlans);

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

  const eventTitle = event?.title || "The Office Gang’s October plan";
  const planTitle = topPlan?.title || topIdea?.title || "Rooftop cinema & dinner";
  const fitScore = topPlan?.fitScore ?? topScore?.groupFitScore ?? event?.topFitScore ?? 96;

  const costRaw = topPlan?.costPerHead ?? topIdea?.estCostPerHead ?? 780;
  const cost = costRaw > 1000 ? Math.round(costRaw / 100) : costRaw;
  const venue = topPlan?.venue?.name || topIdea?.location?.name || "Terrace at Olive";
  const attendable = topScore?.attendableCount ?? participants.length ?? 5;
  const totalCount = participants.length > 0 ? participants.length : 5;

  const avatars =
    participants.length > 0
      ? participants.map((p) => getInitials(p.displayName || p.uid))
      : ["PK", "RS", "AM", "NK", "SJ"];

  const breakdown = [
    ["Availability", topScore?.breakdown?.availability ?? 100],
    ["Budget fit", topScore?.breakdown?.budgetFit ?? 96],
    ["Preference", topScore?.breakdown?.preference ?? 92],
    ["Travel", topScore?.breakdown?.travel ?? 88],
    ["Fairness", topScore?.breakdown?.fairness ?? 95],
  ];

  const reasons = topScore?.explanation && topScore.explanation.length > 0
    ? topScore.explanation.map((e) => e.text)
    : [
        "Everyone is free on Saturday evening.",
        "It fits every private budget — no compromises needed.",
        "Four of five people ranked it in their top two.",
        "Average travel time stays under 25 minutes.",
      ];

  const people =
    participants.length > 0
      ? participants.map((p, i) => [
          getInitials(p.displayName || p.uid),
          p.displayName || "Member",
          topScore?.memberSatisfaction?.[p.uid] ?? (98 - i * 3),
        ])
      : [
          ["PK", "You", 98],
          ["RS", "Riya", 96],
          ["AM", "Aman", 94],
          ["NK", "Nikhil", 91],
          ["SJ", "Sia", 89],
        ];

  const runnerUpIdeas = ideas.filter((i) => i.id !== topIdea?.id).slice(0, 2);

  return (
    <main className="event-page">
      <div className="event-top">
        <Link className="back-link" href="/dashboard">
          ← Back to dashboard
        </Link>
        <div className="avatar-stack">
          {avatars.map((initials, i) => (
            <span className="avatar" key={`${initials}-${i}`}>
              {initials}
            </span>
          ))}
        </div>
      </div>
      <h1 className="event-name">{eventTitle}</h1>
      <span className="category-badge">✦ AI recommendation ready</span>
      <section className="decision-strip">
        <span className="decision-icon">✦</span>
        <div>
          <b>Current decision: {planTitle}</b>
          <p>Best fit so far — waiting for you to make the final call.</p>
        </div>
      </section>
      <nav className="event-stepper">
        {steps.map((step, index) => (
          <span className={`step ${index < 4 ? "done" : index === 4 ? "current" : ""}`} key={step}>
            <span>{index < 4 ? "✓" : index + 1}</span>
            {step}
          </span>
        ))}
      </nav>
      <section className="card plan-hero">
        <div className="hero-plan-detail">
          <div className="large-art">🎬</div>
          <div>
            <span className="category-badge">{topIdea?.category || "Movie & dinner"}</span>
            <h2>{planTitle}</h2>
            <span className="plan-date">Saturday · 18 October · 6:30 PM</span>
            <div className="plan-metrics">
              <div>
                PER PERSON<b>₹{cost}</b>
              </div>
              <div>
                TRAVEL TIME<b>18 min</b>
              </div>
              <div>
                VENUE<b>{venue}</b>
              </div>
              <div>
                ATTENDANCE<b>{attendable} / {totalCount} can join</b>
              </div>
            </div>
          </div>
        </div>
        <div className="fit-panel">
          <div className="fit-ring">
            <div className="fit-inner">
              <b>{fitScore}%</b>
              <small>GROUP FIT</small>
            </div>
          </div>
          <span>↑ 4% from last round</span>
        </div>
      </section>
      <div className="plan-content-grid">
        <section className="card">
          <div className="card-top">
            <h2>Score breakdown</h2>
            <span className="small-score">Excellent match</span>
          </div>
          <div className="breakdown-list">
            {breakdown.map(([label, value]) => (
              <div className="breakdown-row" key={label as string}>
                <span>{label}</span>
                <div className="progress-track">
                  <div className="progress-fill" style={{ width: `${value}%` }} />
                </div>
                <b>{value}%</b>
              </div>
            ))}
          </div>
        </section>
        <section className="card">
          <div className="card-top">
            <h2>Why this plan?</h2>
          </div>
          <div className="reason-list">
            {reasons.map((reason) => (
              <div className="reason" key={reason}>
                <span className="check">✓</span>
                {reason}
              </div>
            ))}
          </div>
        </section>
      </div>
      <section className="card satisfaction-card">
        <div className="card-top">
          <div>
            <h2>Member satisfaction</h2>
            <p style={{ margin: "5px 0 0", color: "#84868f", fontSize: 11 }}>
              Private constraints stay private. This shows how well the plan works overall.
            </p>
          </div>
          <span className="category-badge">Fair for everyone</span>
        </div>
        {people.map(([initials, name, score]) => (
          <div className="member-row" key={name as string}>
            <span className="avatar">{initials}</span>
            <div>
              {name}
              <div className="progress-track">
                <div className="progress-fill" style={{ width: `${score}%` }} />
              </div>
            </div>
            <b>{score}%</b>
          </div>
        ))}
      </section>
      <section className="runner-section">
        <div className="runner-heading">
          <div>
            <span className="section-kicker">ALSO CONSIDERED</span>
            <h2>Strong runner-ups</h2>
          </div>
          <p>The best alternatives if your group wants a different pace.</p>
        </div>
        <div className="runner-grid">
          {runnerUpIdeas.length > 0 ? (
            runnerUpIdeas.map((idea, idx) => {
              const rCost = idea.estCostPerHead > 1000 ? Math.round(idea.estCostPerHead / 100) : idea.estCostPerHead;
              const tone = idx === 0 ? "blue" : "peach";
              const rFit = 88 - idx * 6;
              return (
                <article className="card runner-card" key={idea.id}>
                  <div className={`runner-art ${tone}`}>
                    <span>{idx === 0 ? "🎳" : "🍝"}</span>
                    <span>{rFit}% fit</span>
                  </div>
                  <div>
                    <span className="muted-label">PLAN {idx === 0 ? "B" : "C"} · {idea.category?.toUpperCase() || "ACTIVITY"}</span>
                    <h3>{idea.title}</h3>
                    <p>Sunday · 5:00 PM · ₹{rCost} each</p>
                  </div>
                  <button className="button button-secondary">Compare plan</button>
                </article>
              );
            })
          ) : (
            <>
              <article className="card runner-card">
                <div className="runner-art blue">
                  🎳<span>88% fit</span>
                </div>
                <div>
                  <span className="muted-label">PLAN B · ACTIVE</span>
                  <h3>Bowling at Strike</h3>
                  <p>Sunday · 5:00 PM · ₹650 each</p>
                </div>
                <button className="button button-secondary">Compare plan</button>
              </article>
              <article className="card runner-card">
                <div className="runner-art peach">
                  🍝<span>82% fit</span>
                </div>
                <div>
                  <span className="muted-label">PLAN C · FOOD</span>
                  <h3>Pasta-making workshop</h3>
                  <p>Saturday · 4:00 PM · ₹900 each</p>
                </div>
                <button className="button button-secondary">Compare plan</button>
              </article>
            </>
          )}
        </div>
      </section>
      <div className="sticky-actions">
        <button className="button button-secondary">↻ Re-run</button>
        <Link href={`/events/${eventId}/simulator`} className="button button-secondary">
          What-if
        </Link>
        <Link href={`/events/${eventId}/deadlock`} className="button button-secondary">
          Resolve tie
        </Link>
        <Link href={`/events/${eventId}/finalize`} className="button button-primary">
          Lock this plan →
        </Link>
      </div>
    </main>
  );
}
