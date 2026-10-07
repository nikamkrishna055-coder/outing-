"use client";

import { doc, onSnapshot, serverTimestamp, updateDoc } from "firebase/firestore";
import { FormEvent, useEffect, useState } from "react";
import { useParams } from "next/navigation";
import { AppHeader, AppShell } from "./app-shell";
import { useAuth } from "./auth-provider";
import { db } from "../lib/firebase";
import type { Group } from "../lib/firestore-data";

export function GroupSettingsForm() {
  const { groupId } = useParams<{ groupId: string }>();
  const { user } = useAuth();
  const [group, setGroup] = useState<Group | null>(null);
  const [name, setName] = useState("");
  const [description, setDescription] = useState("");
  const [homeCity, setHomeCity] = useState("");
  const [error, setError] = useState("");
  const [saved, setSaved] = useState(false);
  const [saving, setSaving] = useState(false);
  useEffect(() => onSnapshot(doc(db, "groups", groupId), (snapshot) => {
    if (!snapshot.exists()) { setGroup(null); return; }
    const nextGroup = { id: snapshot.id, ...snapshot.data() } as Group;
    setGroup(nextGroup); setName(nextGroup.name); setDescription(nextGroup.description || ""); setHomeCity(nextGroup.homeCity || "");
  }, () => setError("Couldn’t load group settings.")), [groupId]);

  async function save(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!user || group?.ownerId !== user.uid) return;
    setSaving(true); setError(""); setSaved(false);
    try {
      await updateDoc(doc(db, "groups", groupId), { name: name.trim(), description: description.trim() || null, homeCity: homeCity.trim() || null, updatedAt: serverTimestamp() });
      setSaved(true);
    } catch { setError("Only the group owner can update these settings."); }
    finally { setSaving(false); }
  }

  return <AppShell><AppHeader title="Group settings" subtitle={group?.name || "Loading group…"} />
    <form className="settings-stack" onSubmit={save}><section className="card settings-card"><h2>General</h2><label>Group name<input required maxLength={80} value={name} onChange={(event) => setName(event.target.value)} /></label><label>Description<input value={description} onChange={(event) => setDescription(event.target.value)} /></label><label>Home city<input value={homeCity} onChange={(event) => setHomeCity(event.target.value)} /></label><button className="button button-primary" disabled={saving || group?.ownerId !== user?.uid}>{saving ? "Saving…" : "Save changes"}</button>{group?.ownerId !== user?.uid && <p className="subtle">Only the group owner can change its settings.</p>}</section>{error && <p className="form-error" role="alert">{error}</p>}{saved && <p className="subtle" role="status">Group settings saved.</p>}</form>
  </AppShell>;
}
