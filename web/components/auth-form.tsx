"use client";

import { createUserWithEmailAndPassword, signInWithEmailAndPassword, updateProfile, type UserCredential } from "firebase/auth";
import { doc, getDoc, serverTimestamp, setDoc } from "firebase/firestore";
import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { auth, db } from "../lib/firebase";

const quickLoginAccounts = [
  { name: "Pushkar", email: "pushkarshinde141@gmail.com", password: "Pushkar@123" },
  { name: "Sagar", email: "sagarsantoshpradhan1710@gmail.com", password: "Sagar@123" },
  { name: "Navin", email: "gadadenavinkumar@gmail.com", password: "Navin@123" },
];

function friendlyError(error: unknown) {
  const code = typeof error === "object" && error && "code" in error ? String(error.code) : "";
  if (code === "auth/invalid-credential") return "That email or password doesn’t match an account.";
  if (code === "auth/email-already-in-use") return "An account already exists for this email. Try signing in.";
  if (code === "auth/weak-password") return "Use a password with at least 6 characters.";
  if (code === "auth/invalid-email") return "Enter a valid email address.";
  return "We couldn’t sign you in. Please try again.";
}

export function AuthForm() {
  const [isRegistering, setIsRegistering] = useState(false);
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [displayName, setDisplayName] = useState("");
  const [error, setError] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const router = useRouter();

  async function finishAuthentication(credential: UserCredential, registeredName = "", initializeProfile = false) {
    if (initializeProfile && registeredName) await updateProfile(credential.user, { displayName: registeredName });
    const profileRef = doc(db, "users", credential.user.uid);
    const profile = await getDoc(profileRef);
    const now = serverTimestamp();
    if (initializeProfile || !profile.exists()) {
      await setDoc(profileRef, {
        name: registeredName || credential.user.displayName || credential.user.email?.split("@")[0] || "Friend",
        email: credential.user.email,
        phone: credential.user.phoneNumber,
        avatarUrl: credential.user.photoURL,
        isAnonymous: credential.user.isAnonymous,
        groupIds: [],
        settings: { pushEnabled: true, emailEnabled: true, locale: "en-IN" },
        createdAt: now,
        updatedAt: now,
        lastActiveAt: now,
      }, { merge: true });
    } else {
      await setDoc(profileRef, { email: credential.user.email, isAnonymous: credential.user.isAnonymous, updatedAt: now, lastActiveAt: now }, { merge: true });
    }
    router.push("/dashboard");
  }

  async function quickLogin(account: (typeof quickLoginAccounts)[number]) {
    setIsRegistering(false);
    setEmail(account.email);
    setPassword(account.password);
    setError("");
    setSubmitting(true);
    try {
      const credential = await signInWithEmailAndPassword(auth, account.email, account.password);
      await finishAuthentication(credential);
    } catch (nextError) {
      setError(friendlyError(nextError));
    } finally {
      setSubmitting(false);
    }
  }

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setSubmitting(true);
    try {
      const credential = isRegistering
        ? await createUserWithEmailAndPassword(auth, email.trim(), password)
        : await signInWithEmailAndPassword(auth, email.trim(), password);
      const registeredName = displayName.trim();
      await finishAuthentication(credential, registeredName, isRegistering);
    } catch (nextError) {
      setError(friendlyError(nextError));
    } finally {
      setSubmitting(false);
    }
  }

  return <form className="auth-form" onSubmit={submit}>
    <span className="section-kicker">{isRegistering ? "JOIN AGREEGO" : "WELCOME BACK"}</span>
    <h1>{isRegistering ? "Start making better plans." : "Let’s make a plan."}</h1>
    <p>{isRegistering ? "Create an account with your email and a password." : "Sign in with your email and password to pick up where your group left off."}</p>
    {isRegistering && <label>Display name<input required value={displayName} onChange={(event) => setDisplayName(event.target.value)} placeholder="What should friends call you?" /></label>}
    <label>Email<input required type="email" autoComplete="email" value={email} onChange={(event) => setEmail(event.target.value)} placeholder="you@example.com" /></label>
    <label>Password<input required type="password" minLength={6} autoComplete={isRegistering ? "new-password" : "current-password"} value={password} onChange={(event) => setPassword(event.target.value)} placeholder="At least 6 characters" /></label>
    {error && <p className="form-error" role="alert">{error}</p>}
    <button className="button button-primary auth-button" disabled={submitting}>{submitting ? "Please wait…" : isRegistering ? "Create account →" : "Sign in →"}</button>
    {!isRegistering && <section className="quick-login" aria-label="Quick login accounts"><div className="quick-login-title"><span>Quick login</span><small>Test accounts</small></div><div className="quick-login-list">{quickLoginAccounts.map((account) => <button type="button" className="quick-login-account" disabled={submitting} onClick={() => void quickLogin(account)} key={account.email}><span className="quick-login-avatar">{account.name.slice(0, 2).toUpperCase()}</span><span><b>{account.name}</b><small>{account.email}</small></span><i>Login →</i></button>)}</div></section>}
    <button type="button" className="text-button" onClick={() => { setIsRegistering(!isRegistering); setError(""); }}>{isRegistering ? "Already have an account? Sign in" : "New here? Create an account"}</button>
  </form>;
}
