"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { AppHeader, AppShell } from "../../components/app-shell";
import { useAuth } from "../../components/auth-provider";
import { EventData, subscribeToUserEvents } from "../../lib/firestore-service";

const defaultStats = [
  ["✦", "Needs attention", "03"],
  ["◌", "Active events", "06"],
  ["✓", "Locked plans", "12"],
  ["₹", "Pending payments", "₹1,850"],
];
const defaultResponses = [
  ["Responded", "18", "72%"],
  ["Pending", "5", "20%"],
  ["Declined", "2", "8%"],
];
const defaultIdeas = [
  ["Bowling", 76, 12],
  ["Movie night", 62, 10],
  ["Dinner", 48, 8],
];

const categoryEmoji: Record<string, string> = {
  bowling: "🎳",
  sports: "🎳",
  movie: "🎬",
  dinner: "🍝",
  food: "🍝",
  chill: "☕",
  adventure: "🧗",
};

export default function DashboardPage() {
  const { user } = useAuth();
  const [events, setEvents] = useState<EventData[]>([]);

  useEffect(() => {
    const unsub = subscribeToUserEvents(user?.uid, (fetched) => {
      setEvents(fetched);
    });
    return () => unsub();
  }, [user?.uid]);

  const activeCount = events.filter((e) => e.status !== "completed").length;
  const lockedCount = events.filter((e) => e.status === "locked").length;

  const stats =
    events.length > 0
      ? [
          ["✦", "Needs attention", String(events.filter((e) => e.status === "voting").length).padStart(2, "0")],
          ["◌", "Active events", String(activeCount).padStart(2, "0")],
          ["✓", "Locked plans", String(lockedCount).padStart(2, "0")],
          ["₹", "Pending payments", "₹1,850"],
        ]
      : defaultStats;

  const topEvent = events[0] || null;
  const displayName = user?.displayName || user?.email?.split("@")[0] || "Pushkar";

  return (
    <AppShell>
      <AppHeader
        title="Dashboard"
        subtitle={`Hello ${displayName}, here’s what your people are planning.`}
      />
      <div className="dashboard-grid">
        <section className="main-column">
          <div className="stats-row">
            {stats.map(([icon, label, value]) => (
              <div className="stat-card" key={label}>
                <span className="stat-icon">{icon}</span>
                <div>
                  <span className="stat-label">{label}</span>
                  <strong className="stat-number">{value}</strong>
                </div>
              </div>
            ))}
          </div>
          <div className="analytics-row">
            <section className="card">
              <div className="card-top">
                <h2>Group responses</h2>
                <button className="dropdown-pill">This week⌄</button>
              </div>
              <div className="response-layout">
                <div className="donut">
                  <div className="donut-hole">
                    <small>TOTAL</small>
                    <b>25</b>
                  </div>
                </div>
                <div className="legend">
                  {defaultResponses.map(([label, value, percent]) => (
                    <div className="legend-row" key={label}>
                      <i className="legend-bar" />
                      <span>{label}</span>
                      <b>
                        {value} <em>{percent}</em>
                      </b>
                    </div>
                  ))}
                </div>
              </div>
            </section>
            <section className="card">
              <div className="card-top">
                <div>
                  <h2>Fit score trend</h2>
                  <div className="fit-value">
                    Average group fit<b>88%</b>
                  </div>
                </div>
                <button className="dropdown-pill">Last 6 months⌄</button>
              </div>
              <div className="chart">
                {[43, 72, 61, 85, 67, 94].map((height, index) => (
                  <div className="bar-wrap" key={index}>
                    <i className="bar" style={{ height: `${height}%` }} />
                    <small>{["May", "Jun", "Jul", "Aug", "Sep", "Oct"][index]}</small>
                  </div>
                ))}
              </div>
            </section>
          </div>
          <section className="card">
            <div className="card-top">
              <h2>Popular ideas</h2>
              <button className="dropdown-pill">This month⌄</button>
            </div>
            <div className="popular-list">
              {defaultIdeas.map(([name, percent, count]) => (
                <div className="progress-item" key={name as string}>
                  <span>{name}</span>
                  <div className="progress-track">
                    <div className="progress-fill" style={{ width: `${percent}%` }}>
                      {percent}%
                    </div>
                  </div>
                  <b>{count}</b>
                </div>
              ))}
            </div>
          </section>
          <section className="card all-events">
            <div className="card-top all-events-header">
              <h2>All events</h2>
              <Link
                href={topEvent ? `/events/${topEvent.id}/plan` : "/events/demo/plan"}
                className="dropdown-pill"
              >
                View all →
              </Link>
            </div>
            <div className="events-grid">
              {events.length > 0 ? (
                events.map((evt) => {
                  const tone = "movie";
                  const emoji = categoryEmoji[tone] || "✦";
                  const sub = `${evt.participantCount ? `${evt.participantCount} friends` : "The Crew"} · ${evt.status}`;
                  const status = evt.topFitScore ? `${evt.topFitScore}% match` : "AI plan ready";
                  return (
                    <Link
                      href={`/events/${evt.id}/plan`}
                      className="event-card"
                      key={evt.id}
                    >
                      <div className={`event-card-art ${tone}`}>
                        <span className="category">{evt.status || "active"}</span>
                        <span>{emoji}</span>
                      </div>
                      <h3>{evt.title}</h3>
                      <p>{sub}</p>
                      <span className="event-status">{status}</span>
                    </Link>
                  );
                })
              ) : (
                [
                  ["🎳", "bowling", "Bowling at Strike", "The Weekend Crew · Sun, 12 Oct", "4/6 responded"],
                  ["🎬", "movie", "Rooftop movie night", "The Office Gang · Sat, 18 Oct", "AI plan ready"],
                  ["🍝", "dinner", "Anika’s birthday dinner", "College friends · Fri, 24 Oct", "2 days left"],
                ].map(([emoji, tone, title, sub, status]) => (
                  <Link href="/events/demo/plan" className="event-card" key={title as string}>
                    <div className={`event-card-art ${tone}`}>
                      <span className="category">{tone}</span>
                      <span>{emoji}</span>
                    </div>
                    <h3>{title}</h3>
                    <p>{sub}</p>
                    <span className="event-status">{status}</span>
                  </Link>
                ))
              )}
            </div>
          </section>
        </section>
        <aside className="right-column">
          <section className="card featured-card">
            <div className="featured-art">
              <span>🎬</span>
            </div>
            <span className="category-badge" style={{ display: "inline-block", marginTop: 12 }}>
              {topEvent ? "Active outing" : "Movie & dinner"}
            </span>
            <h2>{topEvent ? topEvent.title : "Rooftop cinema night"}</h2>
            <p>{topEvent?.description || "Terrace at Olive, Indiranagar"}</p>
            <p className="featured-description">
              The current best match for your friends.
            </p>
            <div className="featured-footer">
              <span>◷ Sat, 18 Oct · 6:30 PM</span>
              <Link
                href={topEvent ? `/events/${topEvent.id}/plan` : "/events/demo/plan"}
                className="button button-primary"
              >
                View details
              </Link>
            </div>
          </section>
          <section className="card calendar-card">
            <div className="month-head">
              <b>October 2026</b>
              <div className="month-arrows">
                <button>‹</button>
                <button>›</button>
              </div>
            </div>
            <div className="calendar-week">
              {["S", "M", "T", "W", "T", "F", "S"].map((day, i) => (
                <span key={`${day}${i}`}>{day}</span>
              ))}
            </div>
            <div className="calendar-days">
              {[
                27, 28, 29, 30, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
                20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31,
              ].map((day, index) => (
                <span
                  key={index}
                  className={`${index < 4 ? "muted " : ""}${day === 18 ? "selected " : ""}${
                    [12, 18, 24].includes(day) ? "has-dot" : ""
                  }`}
                >
                  {day}
                </span>
              ))}
            </div>
          </section>
          <section className="card upcoming-card">
            <h2>Coming up</h2>
            <div className="upcoming-list">
              {[
                ["18", "SAT", "Rooftop cinema", "6:30 PM · Indiranagar"],
                ["24", "FRI", "Birthday dinner", "8:00 PM · Koramangala"],
                ["31", "FRI", "Bowling night", "5:00 PM · Whitefield"],
              ].map(([date, day, title, sub]) => (
                <div className="upcoming-item" key={title}>
                  <span className="date-block">
                    <b>{date}</b>
                    {day}
                  </span>
                  <div>
                    <b>{title}</b>
                    <p>{sub}</p>
                  </div>
                </div>
              ))}
            </div>
          </section>
        </aside>
      </div>
    </AppShell>
  );
}
