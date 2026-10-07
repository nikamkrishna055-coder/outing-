"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { AppHeader, AppShell } from "./app-shell";
import { useAuth } from "./auth-provider";
import { subscribeToMyEvents, subscribeToMyGroups, toDate, type Group, type OutingEvent } from "../lib/firestore-data";
import { CalendarWidget } from "./calendar-view";

export function DashboardContent() {
  const { user } = useAuth();
  const [events, setEvents] = useState<OutingEvent[]>([]);
  const [groups, setGroups] = useState<Group[]>([]);
  const [error, setError] = useState("");
  useEffect(() => {
    if (!user) return;
    const unsubEvents = subscribeToMyEvents(user.uid, setEvents, (cause) => setError(`Couldn’t load events: ${cause.message}`));
    const unsubGroups = subscribeToMyGroups(user.uid, setGroups, (cause) => setError(`Couldn’t load groups: ${cause.message}`));
    return () => { unsubEvents(); unsubGroups(); };
  }, [user]);
  const activeEvents = events.filter((event) => !["completed", "cancelled"].includes(event.status));
  const completedEvents = events.filter((event) => event.status === "completed");
  const statusCounts = [
    { label: "Planning", value: events.filter((event) => event.status === "draft").length, tone: "orange" },
    { label: "Voting", value: events.filter((event) => event.status === "voting").length, tone: "dark" },
    { label: "Locked", value: events.filter((event) => event.status === "locked").length, tone: "soft" },
  ];
  const pipelineTotal = Math.max(1, statusCounts.reduce((total, item) => total + item.value, 0));
  const planningEnd = (statusCounts[0].value / pipelineTotal) * 100;
  const votingEnd = planningEnd + (statusCounts[1].value / pipelineTotal) * 100;
  const monthlyActivity = Array.from({ length: 6 }, (_, index) => {
    const date = new Date();
    date.setMonth(date.getMonth() - (5 - index));
    const value = events.filter((event) => {
      const created = toDate(event.createdAt);
      return created !== null && created.getMonth() === date.getMonth() && created.getFullYear() === date.getFullYear();
    }).length;
    return { label: new Intl.DateTimeFormat("en-IN", { month: "short" }).format(date), value };
  });
  const maxMonthlyActivity = Math.max(1, ...monthlyActivity.map((item) => item.value));

  return <AppShell><AppHeader title="Dashboard" subtitle={`Hello ${user?.displayName || user?.email?.split("@")[0] || "there"}, here’s what your people are planning.`} />
    <div className="dashboard-grid"><section className="main-column">
      <div className="stats-row">
        {[["◌", "Your groups", String(groups.length)], ["✦", "Active events", String(activeEvents.length)], ["✓", "Completed", String(completedEvents.length)], ["☺", "People planning", String(new Set(events.flatMap((event) => event.participantIds)).size)]].map(([icon, label, value]) => <div className="stat-card" key={label}><span className="stat-icon">{icon}</span><div><span className="stat-label">{label}</span><strong className="stat-number">{value}</strong></div></div>)}
      </div>
      {error && <p className="form-error" role="alert">{error}</p>}
      <section className="analytics-row dashboard-analytics" aria-label="Dashboard analytics">
        <div className="card analytics-card"><div className="card-top"><div><span className="section-kicker">EVENT PIPELINE</span><h2>Where plans stand</h2></div><span className="analytics-total">{events.length} total</span></div><div className="pipeline-chart"><div className="pipeline-donut" style={{ background: `conic-gradient(var(--orange) 0 ${planningEnd}%, #242733 ${planningEnd}% ${votingEnd}%, #d6b4e2 ${votingEnd}% 100%)` }}><div><small>ACTIVE</small><b>{activeEvents.length}</b></div></div><div className="pipeline-legend">{statusCounts.map((item) => <div className={`pipeline-legend-row ${item.tone}`} key={item.label}><i /><span>{item.label}</span><b>{item.value}</b><em>{Math.round((item.value / pipelineTotal) * 100)}%</em></div>)}</div></div></div>
        <div className="card analytics-card"><div className="card-top"><div><span className="section-kicker">ACTIVITY</span><h2>New plans over time</h2></div><span className="analytics-total">Last 6 months</span></div><div className="activity-chart">{monthlyActivity.map((item) => <div className="activity-bar-wrap" key={`${item.label}-${item.value}`}><div className="activity-bar" style={{ height: `${Math.max(12, (item.value / maxMonthlyActivity) * 100)}%` }}><span>{item.value || ""}</span></div><small>{item.label}</small></div>)}</div></div>
      </section>
      <section className="card all-events dashboard-events"><div className="card-top all-events-header"><div><span className="section-kicker">IN PROGRESS</span><h2>Your events</h2></div><Link href="/events" className="dropdown-pill">View all →</Link></div><div className="events-grid dashboard-events-grid">{activeEvents.slice(0, 6).map((event, index) => <Link href={`/events/${event.id}`} className="event-card event-list-card dashboard-event-card" key={event.id}><div className={`event-card-art ${index % 3 === 1 ? "lavender" : index % 3 === 2 ? "peach" : "blue"}`}><span className="event-art-icon">{event.createdFrom === "chat_import" ? "⌁" : event.status === "locked" ? "✓" : "✦"}</span><span className={`event-art-status ${event.status}`}>{event.status.replaceAll("_", " ")}</span></div><div className="event-card-copy"><h3>{event.title}</h3><p>{groups.find((group) => group.id === event.groupId)?.name || "Group plan"}</p><div className="event-card-meta"><span>{event.participantCount} people</span><b>Open event →</b></div></div></Link>)}
        {!activeEvents.length && <div className="empty-state"><h3>No events yet</h3><p>Create an event for one of your groups to get started.</p><Link href="/events/new" className="button button-primary">Create an event →</Link></div>}
      </div></section>
      <section className="card"><div className="card-top"><h2>Your groups</h2><Link href="/groups" className="dropdown-pill">View groups →</Link></div><div className="popular-list">{groups.slice(0, 4).map((group) => <Link href={`/groups/${group.id}`} className="progress-item" key={group.id}><span>{group.name}</span><div className="progress-track"><div className="progress-fill" style={{ width: `${Math.min(100, group.memberCount * 10)}%` }}>{group.memberCount} members</div></div><b>→</b></Link>)}{!groups.length && <p className="subtle">Create a group to start planning together.</p>}</div></section>
    </section><aside className="right-column"><section className="card featured-card"><span className="section-kicker">GET STARTED</span><h2>Plan something together</h2><p>Create a group, add an event and bring everyone into the same plan.</p><Link href="/events/new" className="button button-primary">Create an event →</Link></section>
      <CalendarWidget events={events} />
    </aside></div>
  </AppShell>;
}
