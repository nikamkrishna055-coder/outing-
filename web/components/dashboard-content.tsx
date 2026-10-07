"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { AppHeader, AppShell } from "./app-shell";
import { useAuth } from "./auth-provider";
import { subscribeToMyEvents, subscribeToMyGroups, type Group, type OutingEvent } from "../lib/firestore-data";

export function DashboardContent() {
  const { user } = useAuth();
  const [events, setEvents] = useState<OutingEvent[]>([]);
  const [groups, setGroups] = useState<Group[]>([]);
  const [error, setError] = useState("");
  useEffect(() => {
    if (!user) return;
    const unsubEvents = subscribeToMyEvents(user.uid, setEvents, () => setError("Couldn’t load events. Check Firestore rules and indexes."));
    const unsubGroups = subscribeToMyGroups(user.uid, setGroups, () => setError("Couldn’t load groups. Check Firestore rules and indexes."));
    return () => { unsubEvents(); unsubGroups(); };
  }, [user]);
  const activeEvents = events.filter((event) => !["completed", "cancelled"].includes(event.status));
  const completedEvents = events.filter((event) => event.status === "completed");

  return <AppShell><AppHeader title="Dashboard" subtitle={`Hello ${user?.displayName || user?.email?.split("@")[0] || "there"}, here’s what your people are planning.`} />
    <div className="dashboard-grid"><section className="main-column">
      <div className="stats-row">
        {[["◌", "Your groups", String(groups.length)], ["✦", "Active events", String(activeEvents.length)], ["✓", "Completed", String(completedEvents.length)], ["☺", "People planning", String(new Set(events.flatMap((event) => event.participantIds)).size)]].map(([icon, label, value]) => <div className="stat-card" key={label}><span className="stat-icon">{icon}</span><div><span className="stat-label">{label}</span><strong className="stat-number">{value}</strong></div></div>)}
      </div>
      {error && <p className="form-error" role="alert">{error}</p>}
      <section className="card all-events"><div className="card-top all-events-header"><h2>Your events</h2><Link href="/events" className="dropdown-pill">View all →</Link></div><div className="events-grid">{activeEvents.slice(0, 6).map((event) => <Link href={`/events/${event.id}`} className="event-card" key={event.id}><div className="event-card-art blue"><span>◒</span></div><h3>{event.title}</h3><p>{groups.find((group) => group.id === event.groupId)?.name || "Group outing"}</p><span className="event-status">{event.status.replaceAll("_", " ")}</span></Link>)}
        {!activeEvents.length && <div className="empty-state"><h3>No events yet</h3><p>Create an event for one of your groups to get started.</p><Link href="/events/new" className="button button-primary">Create an event →</Link></div>}
      </div></section>
      <section className="card"><div className="card-top"><h2>Your groups</h2><Link href="/groups" className="dropdown-pill">View groups →</Link></div><div className="popular-list">{groups.slice(0, 4).map((group) => <Link href={`/groups/${group.id}`} className="progress-item" key={group.id}><span>{group.name}</span><div className="progress-track"><div className="progress-fill" style={{ width: `${Math.min(100, group.memberCount * 10)}%` }}>{group.memberCount} members</div></div><b>→</b></Link>)}{!groups.length && <p className="subtle">Create a group to start planning together.</p>}</div></section>
    </section><aside className="right-column"><section className="card featured-card"><span className="section-kicker">GET STARTED</span><h2>Plan something together</h2><p>Create a group, add an event and bring everyone into the same plan.</p><Link href="/events/new" className="button button-primary">Create an event →</Link></section>
      <section className="card upcoming-card"><h2>Recent events</h2><div className="upcoming-list">{events.slice(0, 5).map((event) => <Link href={`/events/${event.id}`} className="upcoming-item" key={event.id}><span className="date-block"><b>◒</b>EVENT</span><div><b>{event.title}</b><p>{event.status.replaceAll("_", " ")}</p></div></Link>)}{!events.length && <p className="subtle">Your events will show here.</p>}</div></section>
    </aside></div>
  </AppShell>;
}
