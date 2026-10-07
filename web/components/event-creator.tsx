"use client";

import { addDoc, collection, serverTimestamp } from "firebase/firestore";
import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { db } from "../lib/firebase";
import { useAuth } from "./auth-provider";

export function EventCreator() {
  const [description, setDescription] = useState("");
  const [error, setError] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const { user, loading } = useAuth();
  const router = useRouter();

  async function createEvent(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    if (!user) { setError("Sign in before creating an event."); return; }
    if (description.trim().length < 8) { setError("Tell us a little more about the outing."); return; }
    setSubmitting(true);
    try {
      const eventDocument = await addDoc(collection(db, "events"), {
        title: description.trim().slice(0, 72),
        description: description.trim(),
        organizerId: user.uid,
        organizerEmail: user.email,
        status: "collecting-preferences",
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      });
      router.push(`/events/${eventDocument.id}/preferences`);
    } catch {
      setError("We couldn’t create that event. Check your Firestore rules and try again.");
    } finally {
      setSubmitting(false);
    }
  }

  return <form className="describe-row" onSubmit={createEvent}><input required value={description} onChange={(event) => setDescription(event.target.value)} placeholder="e.g. Low-key birthday dinner this month, under ₹1,000 each…"/><button className="button button-primary" disabled={loading || submitting}>{submitting ? "Creating…" : "Generate options →"}</button>{error && <p className="form-error creator-error">{error}</p>}</form>;
}
