"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { AppHeader, AppShell } from "./app-shell";
import { useAuth } from "./auth-provider";
import { subscribeToMyEvents, type OutingEvent } from "../lib/firestore-data";

export function EventsList() {
  const { user } = useAuth();
  const [events, setEvents] = useState<OutingEvent[]>([]);
  const [error, setError] = useState("");
  const [filter, setFilter] = useState<"all" | "active" | "completed">("all");
  const [query, setQuery] = useState("");
  useEffect(() => user ? subscribeToMyEvents(user.uid, setEvents, () => setError("Couldn’t load events. Check your Firestore rules and indexes.")) : undefined, [user]);
  const filteredEvents = useMemo(() => events.filter((event) => {
    const matchesFilter = filter === "all" || (filter === "completed" ? event.status === "completed" : !["completed", "cancelled"].includes(event.status));
    return matchesFilter && `${event.title} ${event.locationHint || ""}`.toLowerCase().includes(query.toLowerCase());
  }), [events, filter, query]);
  return <AppShell><AppHeader title="Your events" subtitle="Plans you’re organizing or joining." />
    <div className="events-overview"><div className="events-overview-card"><span className="overview-icon">✦</span><div><small>Total events</small><b>{events.length}</b></div></div><div className="events-overview-card"><span className="overview-icon green">✓</span><div><small>Active plans</small><b>{events.filter((event) => !["completed", "cancelled"].includes(event.status)).length}</b></div></div><div className="events-overview-card"><span className="overview-icon purple">◷</span><div><small>Completed</small><b>{events.filter((event) => event.status === "completed").length}</b></div></div></div>
    <section className="card all-events events-panel"><div className="card-top all-events-header"><div><span className="section-kicker">YOUR PLANS</span><h2>All events</h2></div><Link href="/events/new" className="button button-primary">Create an event →</Link></div>{error && <p className="form-error" role="alert">{error}</p>}<div className="events-toolbar"><div className="event-filters" role="tablist" aria-label="Filter events">{([["all", "All"], ["active", "Active"], ["completed", "Completed"]] as const).map(([value, label]) => <button type="button" role="tab" aria-selected={filter === value} className={filter === value ? "active" : ""} onClick={() => setFilter(value)} key={value}>{label}</button>)}</div><input className="events-search" value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search events" aria-label="Search events" /></div><div className="events-grid event-list-grid">{filteredEvents.map((event, index) => <Link href={`/events/${event.id}`} className="event-card event-list-card" key={event.id}><div className={`event-card-art ${index % 3 === 1 ? "lavender" : index % 3 === 2 ? "peach" : "blue"}`}><span className="event-art-icon">{event.createdFrom === "chat_import" ? "⌁" : event.status === "completed" ? "✓" : event.status === "locked" ? "⌁" : "✦"}</span><span className={`event-art-status ${event.status}`}>{event.status.replaceAll("_", " ")}</span></div><div className="event-card-copy"><h3>{event.title}</h3><p>{event.locationHint || "Location to be decided"}</p><div className="event-card-meta"><span>{event.participantCount} people</span><b>View plan →</b></div></div></Link>)}{!filteredEvents.length && !error && <div className="events-empty"><span>✦</span><h3>{events.length ? "No matching events" : "No events yet"}</h3><p>{events.length ? "Try another search or filter." : "Create an event for a group to get started."}</p>{!events.length && <Link href="/events/new" className="button button-primary">Create your first event →</Link>}</div>}</div></section>
  </AppShell>;
}
