"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { AppHeader, AppShell } from "./app-shell";
import { useAuth } from "./auth-provider";
import { subscribeToMyEvents, type OutingEvent } from "../lib/firestore-data";

export function EventsList() {
  const { user } = useAuth();
  const [events, setEvents] = useState<OutingEvent[]>([]);
  const [error, setError] = useState("");
  useEffect(() => user ? subscribeToMyEvents(user.uid, setEvents, () => setError("Couldn’t load events. Check your Firestore rules and indexes.")) : undefined, [user]);
  return <AppShell><AppHeader title="Your events" subtitle="Plans you’re organizing or joining." />
    <section className="card all-events"><div className="card-top all-events-header"><h2>Events</h2><Link href="/events/new" className="button button-primary">Create an event →</Link></div>{error && <p className="form-error" role="alert">{error}</p>}<div className="events-grid">{events.map((event) => <Link href={`/events/${event.id}`} className="event-card" key={event.id}><div className="event-card-art blue"><span>◒</span></div><h3>{event.title}</h3><p>{event.status.replaceAll("_", " ")} · {event.participantCount} participants</p><span className="event-status">{event.groupId}</span></Link>)}{!events.length && !error && <p className="subtle">No events yet. Create one for a group to get started.</p>}</div></section>
  </AppShell>;
}
