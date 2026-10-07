"use client";

import { arrayUnion, collection, doc, serverTimestamp, writeBatch } from "firebase/firestore";
import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { db } from "../lib/firebase";
import { useAuth } from "./auth-provider";

export function GroupCreator() {
  const { user } = useAuth();
  const router = useRouter();
  const [name, setName] = useState("");
  const [description, setDescription] = useState("");
  const [homeCity, setHomeCity] = useState("");
  const [error, setError] = useState("");
  const [saving, setSaving] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!user) return;
    setError("");
    setSaving(true);
    try {
      const groupRef = doc(collection(db, "groups"));
      const timestamp = serverTimestamp();
      const batch = writeBatch(db);
      batch.set(groupRef, {
        name: name.trim(),
        description: description.trim() || null,
        avatarUrl: null,
        ownerId: user.uid,
        memberCount: 1,
        memberIds: [user.uid],
        inviteCode: "",
        homeCity: homeCity.trim() || null,
        activeEventCount: 0,
        createdAt: timestamp,
        updatedAt: timestamp,
        deletedAt: null,
      });
      batch.set(doc(db, "groups", groupRef.id, "members", user.uid), {
        uid: user.uid,
        displayName: user.displayName || user.email?.split("@")[0] || "Friend",
        avatarUrl: user.photoURL,
        role: "owner",
        status: "active",
        joinedVia: "created",
        joinedAt: timestamp,
        leftAt: null,
      });
      batch.set(doc(db, "users", user.uid), { groupIds: arrayUnion(groupRef.id), updatedAt: timestamp }, { merge: true });
      await batch.commit();
      router.push(`/groups/${groupRef.id}`);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "We couldn’t create this group. Check your Firestore rules and try again.");
    } finally {
      setSaving(false);
    }
  }

  return <form className="card group-form" onSubmit={submit}>
    <label>Group name<input required maxLength={80} value={name} onChange={(event) => setName(event.target.value)} placeholder="e.g. The Weekend Crew" /></label>
    <label>What’s this group about?<input value={description} onChange={(event) => setDescription(event.target.value)} placeholder="Optional description" /></label>
    <label>Home city<input value={homeCity} onChange={(event) => setHomeCity(event.target.value)} placeholder="Optional city" /></label>
    {error && <p className="form-error" role="alert">{error}</p>}
    <button className="button button-primary" disabled={saving}>{saving ? "Creating…" : "Create group →"}</button>
  </form>;
}
