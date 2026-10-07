"use client";

import Link from "next/link";
import { useParams } from "next/navigation";
import { doc, getDoc } from "firebase/firestore";
import { useEffect, useState } from "react";
import { db } from "../../../lib/firebase";
import { useAuth } from "../../../components/auth-provider";

export default function JoinPage() {
  const { inviteCode } = useParams<{ inviteCode: string }>();
  const { user, loading } = useAuth();
  const [state, setState] = useState<"loading" | "login" | "invalid" | "ready">("loading");
  const [invite, setInvite] = useState<Record<string, unknown> | null>(null);
  useEffect(() => {
    if (loading) return;
    if (!user) { setState("login"); return; }
    void getDoc(doc(db, "invites", inviteCode)).then((snapshot) => {
      if (!snapshot.exists() || snapshot.data().isActive !== true) { setState("invalid"); return; }
      setInvite(snapshot.data()); setState("ready");
    }).catch(() => setState("invalid"));
  }, [inviteCode, user, loading]);
  return <main className="auth-page invite-page"><Link href="/" className="brand"><span className="brand-mark">◒</span>Agree<span>Go</span></Link><section className="auth-card invite-card">
    <span className="section-kicker">GROUP INVITE</span>
    <h1>{state === "loading" ? "Checking this invite…" : state === "login" ? "Sign in to continue." : state === "ready" ? "You’ve been invited." : "This invite isn’t available."}</h1>
    {state === "ready" && <><p>Invite type: {String(invite?.type || "group")}</p><p>Joining requires the AgreeGo invite service to be deployed.</p></>}
    {state === "invalid" && <p>The link may have expired or been revoked.</p>}
    {state === "login" && <p>Sign in first, then open this invitation again.</p>}
    {state === "login" ? <Link className="button button-primary auth-button" href="/login">Go to sign in →</Link> : <Link className="button button-secondary auth-button" href="/dashboard">Back to dashboard</Link>}
  </section></main>;
}
