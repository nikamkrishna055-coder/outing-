"use client";

import Link from "next/link";
import { collection, doc, onSnapshot } from "firebase/firestore";
import { useEffect, useState } from "react";
import { AppHeader, AppShell } from "./app-shell";
import { useAuth } from "./auth-provider";
import { db } from "../lib/firebase";
import { subscribeToMyEvents, type OutingEvent } from "../lib/firestore-data";

export type PaymentPlan = {
  id: string;
  title?: string;
  status?: string;
  splitType?: "equal" | "custom";
  totalCost?: number;
  costPerHead?: number;
  paymentSummary?: { collected?: number; paidCount?: number; pendingCount?: number };
  venue?: { name?: string | null };
};

type PaymentRecord = {
  id: string;
  userId: string;
  amount: number;
  currency: string;
  status: string;
  upiDeepLink?: string | null;
};

function formatMoney(paise: number | null | undefined, currency = "INR") {
  if (typeof paise !== "number" || !Number.isFinite(paise)) return "—";
  return new Intl.NumberFormat("en-IN", { style: "currency", currency, maximumFractionDigits: 2 }).format(paise / 100);
}

function paymentLink(value: string | null | undefined) {
  if (!value) return null;
  try {
    const url = new URL(value);
    return url.protocol === "upi:" || url.protocol === "https:" ? value : null;
  } catch {
    return null;
  }
}

function readPayment(id: string, data: Record<string, unknown>): PaymentRecord {
  return {
    id,
    userId: typeof data.userId === "string" ? data.userId : id,
    amount: typeof data.amount === "number" ? data.amount : 0,
    currency: typeof data.currency === "string" ? data.currency : "INR",
    status: typeof data.status === "string" ? data.status : "pending",
    upiDeepLink: typeof data.upiDeepLink === "string" ? data.upiDeepLink : null,
  };
}

export function PaymentDetail({ event, plan, participants }: {
  event: OutingEvent;
  plan: PaymentPlan | null;
  participants: Array<{ id: string; displayName?: unknown }>;
}) {
  const { user } = useAuth();
  const [payments, setPayments] = useState<PaymentRecord[]>([]);
  const [error, setError] = useState("");
  const planId = plan?.id;

  useEffect(() => {
    setPayments([]);
    setError("");
    if (!user || !planId) return;
    if (user.uid === event.organizerId) {
      return onSnapshot(collection(db, "events", event.id, "plans", planId, "payments"), (snapshot) =>
        setPayments(snapshot.docs.map((item) => readPayment(item.id, item.data()))),
      (cause) => setError(cause.message));
    }
    return onSnapshot(doc(db, "events", event.id, "plans", planId, "payments", user.uid), (snapshot) =>
      setPayments(snapshot.exists() ? [readPayment(snapshot.id, snapshot.data())] : []),
    (cause) => setError(cause.message));
  }, [event.id, event.organizerId, planId, user]);

  if (!plan) return <section className="card payment-list"><h2>Payments</h2><p className="subtle">A payment split appears after a plan is locked.</p><Link href={`/events/${event.id}/plan`} className="button button-secondary">View plan</Link></section>;

  const isOrganizer = user?.uid === event.organizerId;
  const currency = event.currency || "INR";
  const computedTotal = isOrganizer ? payments.reduce((sum, payment) => sum + payment.amount, 0) : null;
  const total = plan.totalCost ?? computedTotal;
  const computedCollected = isOrganizer ? payments.filter((payment) => payment.status === "confirmed").reduce((sum, payment) => sum + payment.amount, 0) : null;
  const collected = plan.paymentSummary?.collected ?? computedCollected;
  const remaining = total != null && collected != null ? Math.max(0, total - collected) : null;

  return <div className="workspace-two">
    <section className="card payment-list">
      <div className="card-top"><div><h2>Split the cost</h2><p className="subtle">{plan.venue?.name || plan.title || event.title} · {event.participantCount} people</p></div><span className="category-badge">{plan.splitType === "custom" ? "Custom split" : "Equal split"}</span></div>
      <div className="cost-line"><span>Total outing cost</span><b>{formatMoney(total, currency)}</b></div>
      {error && <p className="form-error" role="alert">{error}</p>}
      {payments.map((payment) => {
        const name = participants.find((person) => person.id === payment.userId)?.displayName;
        const displayName = typeof name === "string" ? name : payment.userId === user?.uid ? "You" : "Member";
        const link = payment.userId === user?.uid ? paymentLink(payment.upiDeepLink) : null;
        return <div className="payer-row" key={payment.id}>
          <span className="avatar">{displayName.slice(0, 2).toUpperCase()}</span><b>{displayName}</b><span>{formatMoney(payment.amount, payment.currency)}</span>
          {link && ["pending", "requested"].includes(payment.status)
            ? <a className="button button-primary" href={link}>Pay now</a>
            : <span className={payment.status === "confirmed" ? "payment-paid" : "payment-pending"}>{payment.status.replaceAll("_", " ")}</span>}
        </div>;
      })}
      {!payments.length && !error && <p className="subtle">{isOrganizer ? "No payment obligations have been created for this plan yet." : "Your payment obligation has not been created yet."}</p>}
    </section>
    <aside className="payment-stats">
      <section className="card"><small>TOTAL</small><b>{formatMoney(total, currency)}</b></section>
      <section className="card"><small>COLLECTED</small><b className="green">{formatMoney(collected, currency)}</b></section>
      <section className="card"><small>REMAINING</small><b className="orange">{formatMoney(remaining, currency)}</b></section>
    </aside>
  </div>;
}

export function PaymentsPageContent() {
  const { user } = useAuth();
  const [events, setEvents] = useState<OutingEvent[]>([]);
  const [mine, setMine] = useState<Record<string, PaymentRecord | null>>({});
  const [error, setError] = useState("");

  useEffect(() => user ? subscribeToMyEvents(user.uid, setEvents, (cause) => setError(cause.message)) : undefined, [user]);
  useEffect(() => {
    setMine({});
    if (!user) return;
    const unsubscribers = events.filter((event) => event.lockedPlanId).map((event) =>
      onSnapshot(doc(db, "events", event.id, "plans", event.lockedPlanId!, "payments", user.uid),
        (snapshot) => setMine((current) => ({ ...current, [event.id]: snapshot.exists() ? readPayment(snapshot.id, snapshot.data()) : null })),
        (cause) => setError(cause.message)));
    return () => unsubscribers.forEach((unsubscribe) => unsubscribe());
  }, [events, user]);

  const lockedEvents = events.filter((event) => event.lockedPlanId);
  const amountDue = Object.values(mine).filter((payment): payment is PaymentRecord => payment !== null && !["confirmed", "waived", "refunded"].includes(payment.status)).reduce((sum, payment) => sum + payment.amount, 0);

  return <AppShell><AppHeader title="Payments" subtitle="Track your shares and plan payment splits." />
    {error && <p className="form-error" role="alert">{error}</p>}
    <div className="payments-overview">
      <section className="card"><small>YOUR OUTSTANDING SHARE</small><h2>{formatMoney(amountDue)}</h2><p className="subtle">Across locked plans with a payment record for you.</p></section>
      <section className="card"><h2>Event payments</h2><div className="upcoming-list">{lockedEvents.map((event) => <Link className="upcoming-item" href={`/events/${event.id}/payments`} key={event.id}><span className="date-block"><b>₹</b></span><div><b>{event.title}</b><p>{mine[event.id] ? `${formatMoney(mine[event.id]?.amount, event.currency)} · ${mine[event.id]?.status.replaceAll("_", " ")}` : "View payment split"}</p></div></Link>)}{!lockedEvents.length && <p className="subtle">Payment splits appear here when an event plan is locked.</p>}</div></section>
    </div>
  </AppShell>;
}
