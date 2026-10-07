"use client";

import { collection, doc, serverTimestamp, Timestamp, writeBatch } from "firebase/firestore";
import { FormEvent, useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { db } from "../lib/firebase";
import { useAuth } from "./auth-provider";
import { subscribeToMyGroups, type Group } from "../lib/firestore-data";
import Link from "next/link";

export function EventCreator() {
  const [description, setDescription] = useState("");
  const [error, setError] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [groups, setGroups] = useState<Group[]>([]);
  const [groupsLoading, setGroupsLoading] = useState(true);
  const [groupId, setGroupId] = useState("");
  const [eventDate, setEventDate] = useState("");
  const { user, loading } = useAuth();
  const router = useRouter();
  const [requestedGroup, setRequestedGroup] = useState("");

  useEffect(() => {
    setRequestedGroup(new URLSearchParams(window.location.search).get("groupId") || "");
  }, []);

  useEffect(() => {
    if (!user) return;
    return subscribeToMyGroups(user.uid, (nextGroups) => {
      setGroupsLoading(false);
      setGroups(nextGroups);
      setGroupId((current) => current || (nextGroups.some((group) => group.id === requestedGroup) ? requestedGroup : nextGroups[0]?.id || ""));
    }, (cause) => { setGroupsLoading(false); setError(`Couldn’t load your groups: ${cause.message}`); });
  }, [user, requestedGroup]);

  async function createEvent(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    if (!user) { setError("Sign in before creating an event."); return; }
    if (!groupId) { setError("Create or choose a group before starting an event."); return; }
    if (description.trim().length < 8) { setError("Tell us a little more about the outing."); return; }
    const selectedDate = eventDate ? new Date(eventDate) : null;
    if (selectedDate && Number.isNaN(selectedDate.getTime())) { setError("Choose a valid event date."); return; }
    setSubmitting(true);
    try {
      const eventRef = doc(collection(db, "events"));
      const timestamp = serverTimestamp();
      const batch = writeBatch(db);
      batch.set(eventRef, {
        groupId,
        title: description.trim().slice(0, 72),
        description: description.trim(),
        organizerId: user.uid,
        status: "draft",
        createdFrom: "one_sentence_prompt",
        originalPrompt: description.trim(),
        chatImportId: null,
        participantIds: [user.uid],
        participantCount: 1,
        dateRange: { start: selectedDate ? Timestamp.fromDate(selectedDate) : null, end: null },
        locationHint: null,
        budgetHint: { min: null, max: null },
        currency: "INR",
        weights: { availability: 0.3, budget: 0.25, preference: 0.2, travel: 0.1, fairness: 0.15 },
        votingDeadline: null,
        rsvpDeadline: null,
        topIdeaId: null,
        topFitScore: null,
        isDeadlocked: false,
        recommendedPlanId: null,
        lockedPlanId: null,
        lockedAt: null,
        lastEngineRunAt: null,
        engineStatus: "idle",
        stats: { ideaCount: 0, voteCount: 0, constraintSubmittedCount: 0, rsvpIn: 0, rsvpMaybe: 0, rsvpOut: 0 },
        calendarEventId: null,
        createdAt: timestamp,
        updatedAt: timestamp,
        completedAt: null,
      });
      batch.set(doc(db, "events", eventRef.id, "participants", user.uid), {
        uid: user.uid,
        displayName: user.displayName || user.email?.split("@")[0] || "Friend",
        avatarUrl: user.photoURL,
        role: "organizer",
        status: "joined",
        hasSubmittedConstraints: false,
        hasSubmittedAvailability: false,
        hasVoted: false,
        isPlaceholder: false,
        importedName: null,
        joinedAt: timestamp,
        lastRespondedAt: null,
      });
      await batch.commit();
      router.push(`/events/${eventRef.id}/preferences`);
    } catch {
      setError("We couldn’t create that event. Check your Firestore rules and try again.");
    } finally {
      setSubmitting(false);
    }
  }

  if (loading) return <p className="subtle">Checking your account…</p>;
  if (!user) return <p className="subtle">Sign in to create an event. <Link href="/login">Go to sign in →</Link></p>;

  return <form className="describe-row" onSubmit={createEvent}>
    {groupsLoading ? <p className="subtle">Loading your groups…</p> : groups.length > 0 ? <label className="event-group-select">Group<select value={groupId} onChange={(event) => setGroupId(event.target.value)}>{groups.map((group) => <option key={group.id} value={group.id}>{group.name}</option>)}</select></label> : <p className="subtle">You need a group before creating an event. <Link href="/groups/new">Create a group →</Link></p>}
    <label className="event-date-select">Date (optional)<input type="datetime-local" value={eventDate} onChange={(event) => setEventDate(event.target.value)} /></label>
    <input required value={description} onChange={(event) => setDescription(event.target.value)} placeholder="e.g. Low-key birthday dinner this month, under ₹1,000 each…"/><button className="button button-primary" disabled={loading || submitting || !groups.length}>{submitting ? "Creating…" : "Create event →"}</button>{error && <p className="form-error creator-error">{error}</p>}
  </form>;
}
