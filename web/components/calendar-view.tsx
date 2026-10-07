"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { AppHeader, AppShell } from "./app-shell";
import { useAuth } from "./auth-provider";
import { subscribeToMyEvents, toDate, type OutingEvent } from "../lib/firestore-data";

function startOfDay(date: Date) {
  return new Date(date.getFullYear(), date.getMonth(), date.getDate());
}

function scheduledEvents(events: OutingEvent[]) {
  return events
    .filter((event) => event.status !== "cancelled")
    .map((event) => ({ event, date: toDate(event.dateRange?.start) }))
    .filter((entry): entry is { event: OutingEvent; date: Date } => entry.date !== null)
    .sort((left, right) => left.date.getTime() - right.date.getTime());
}

export function CalendarWidget({ events }: { events: OutingEvent[] }) {
  const [month, setMonth] = useState(() => {
    const today = new Date();
    return new Date(today.getFullYear(), today.getMonth(), 1);
  });
  const today = startOfDay(new Date());
  const scheduled = scheduledEvents(events);
  const firstWeekday = month.getDay();
  const daysInMonth = new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate();
  const cellCount = Math.ceil((firstWeekday + daysInMonth) / 7) * 7;
  const days = Array.from({ length: cellCount }, (_, index) => new Date(month.getFullYear(), month.getMonth(), index - firstWeekday + 1));
  const upcoming = scheduled.filter(({ date }) => startOfDay(date).getTime() >= today.getTime()).slice(0, 5);

  return <>
    <section className="card calendar-card" aria-label="Event calendar">
      <div className="month-head">
        <b>{new Intl.DateTimeFormat("en-IN", { month: "long", year: "numeric" }).format(month)}</b>
        <div className="month-arrows">
          <button type="button" aria-label="Previous month" onClick={() => setMonth(new Date(month.getFullYear(), month.getMonth() - 1, 1))}>‹</button>
          <button type="button" aria-label="Next month" onClick={() => setMonth(new Date(month.getFullYear(), month.getMonth() + 1, 1))}>›</button>
        </div>
      </div>
      <div className="calendar-week">{["S", "M", "T", "W", "T", "F", "S"].map((day, index) => <span key={`${day}-${index}`}>{day}</span>)}</div>
      <div className="calendar-days">{days.map((date) => {
        const matches = scheduled.filter((entry) => startOfDay(entry.date).getTime() === date.getTime());
        const className = `${date.getMonth() !== month.getMonth() ? "muted " : ""}${date.getTime() === today.getTime() ? "selected " : ""}${matches.length ? "has-dot" : ""}`;
        const label = `${date.toLocaleDateString("en-IN", { dateStyle: "full" })}${matches.length ? `: ${matches.map(({ event }) => event.title).join(", ")}` : ""}`;
        return matches.length
          ? <Link key={date.getTime()} href={`/events/${matches[0].event.id}`} className={className} aria-label={label} title={label}>{date.getDate()}</Link>
          : <span key={date.getTime()} className={className} aria-label={label}>{date.getDate()}</span>;
      })}</div>
    </section>
    <section className="card upcoming-card">
      <h2>Coming up</h2>
      <div className="upcoming-list">{upcoming.map(({ event, date }) => <Link href={`/events/${event.id}`} className="upcoming-item" key={event.id}>
        <span className="date-block"><b>{date.getDate()}</b>{date.toLocaleDateString("en-IN", { weekday: "short" }).toUpperCase()}</span>
        <div><b>{event.title}</b><p>{date.toLocaleString("en-IN", { dateStyle: "medium", timeStyle: "short" })}{event.locationHint ? ` · ${event.locationHint}` : ""}</p></div>
      </Link>)}{!upcoming.length && <p className="subtle">No upcoming dates yet. Set an event date to see it here.</p>}</div>
    </section>
  </>;
}

export function CalendarPageContent() {
  const { user } = useAuth();
  const [events, setEvents] = useState<OutingEvent[]>([]);
  const [error, setError] = useState("");
  useEffect(() => user ? subscribeToMyEvents(user.uid, setEvents, (cause) => setError(cause.message)) : undefined, [user]);

  return <AppShell><AppHeader title="Calendar" subtitle="Dates for your group outings." />
    {error && <p className="form-error" role="alert">{error}</p>}
    <div className="calendar-page-layout"><CalendarWidget events={events} /></div>
  </AppShell>;
}
