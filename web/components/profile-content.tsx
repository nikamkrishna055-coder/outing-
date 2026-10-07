"use client";

import { doc, onSnapshot, serverTimestamp, setDoc } from "firebase/firestore";
import { signOut } from "firebase/auth";
import { FormEvent, useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { AppHeader, AppShell } from "./app-shell";
import { auth, db } from "../lib/firebase";
import { useAuth } from "./auth-provider";

export function ProfileContent() {
  const { user } = useAuth();
  const router = useRouter();
  const [name, setName] = useState("");
  const [phone, setPhone] = useState("");
  const [upiId, setUpiId] = useState("");
  const [defaultCity, setDefaultCity] = useState("");
  const [error, setError] = useState("");
  const [saved, setSaved] = useState(false);
  const [saving, setSaving] = useState(false);
  useEffect(() => {
    if (!user) return;
    return onSnapshot(doc(db, "users", user.uid), (snapshot) => {
      const profile = snapshot.data();
      setName((profile?.name as string) || user.displayName || "");
      setPhone((profile?.phone as string) || "");
      setUpiId((profile?.upiId as string) || "");
      setDefaultCity((profile?.defaultCity as string) || "");
    }, () => setError("Couldn’t load your profile."));
  }, [user]);

  async function save(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!user) return;
    setError(""); setSaved(false); setSaving(true);
    try {
      await setDoc(doc(db, "users", user.uid), {
        name: name.trim(),
        phone: phone.trim() || null,
        email: user.email,
        upiId: upiId.trim() || null,
        defaultCity: defaultCity.trim() || null,
        isAnonymous: user.isAnonymous,
        updatedAt: serverTimestamp(),
      }, { merge: true });
      setSaved(true);
    } catch {
      setError("We couldn’t save your profile. Check your Firestore rules and try again.");
    } finally { setSaving(false); }
  }

  return <AppShell><AppHeader title="Your profile" subtitle="Personalize how your friends see you." /><form className="settings-stack profile-stack" onSubmit={save}>
    <section className="card settings-card"><h2>Profile</h2><span className="large-avatar">{name.slice(0, 2).toUpperCase() || "?"}</span><label>Display name<input required maxLength={80} value={name} onChange={(event) => setName(event.target.value)} /></label><label>Email<input value={user?.email || ""} readOnly /></label><label>Phone<input type="tel" value={phone} onChange={(event) => setPhone(event.target.value)} placeholder="Optional" /></label><label>Default city<input value={defaultCity} onChange={(event) => setDefaultCity(event.target.value)} placeholder="Optional" /></label></section>
    <section className="card settings-card"><h2>Payments</h2><label>UPI ID<input value={upiId} onChange={(event) => setUpiId(event.target.value)} placeholder="yourname@upi" /></label></section>
    {error && <p className="form-error" role="alert">{error}</p>}{saved && <p className="subtle" role="status">Profile saved.</p>}<button className="button button-primary" disabled={saving}>{saving ? "Saving…" : "Save profile"}</button>
    <button className="sign-out" type="button" onClick={async () => { await signOut(auth); router.replace("/login"); }}>Sign out</button>
  </form></AppShell>;
}
