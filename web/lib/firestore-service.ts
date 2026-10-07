"use client";

import {
  collection,
  doc,
  getDoc,
  getDocs,
  onSnapshot,
  query,
  where,
  setDoc,
  addDoc,
  updateDoc,
  serverTimestamp,
  type Unsubscribe,
} from "firebase/firestore";
import { db } from "./firebase";

export interface EventData {
  id: string;
  title: string;
  description?: string;
  organizerId: string;
  organizerEmail?: string;
  status: string;
  participantIds?: string[];
  participantCount?: number;
  topIdeaId?: string | null;
  topFitScore?: number | null;
  isDeadlocked?: boolean;
  recommendedPlanId?: string | null;
  lockedPlanId?: string | null;
  currency?: string;
  createdAt?: any;
  updatedAt?: any;
}

export interface ParticipantData {
  id: string;
  uid: string;
  displayName: string;
  avatarUrl?: string | null;
  role: "organizer" | "participant";
  status: "invited" | "joined" | "declined";
  hasSubmittedConstraints?: boolean;
  hasSubmittedAvailability?: boolean;
  hasVoted?: boolean;
}

export interface IdeaData {
  id: string;
  title: string;
  description?: string;
  category: string;
  estCostPerHead: number; // in rupees or paise
  durationMinutes?: number;
  proposedBy: string;
  source?: string;
  status?: string;
  location?: { name?: string; address?: string };
}

export interface ScoreData {
  id: string;
  ideaId: string;
  groupFitScore: number;
  breakdown?: {
    availability?: number;
    budgetFit?: number;
    preference?: number;
    travel?: number;
    fairness?: number;
  };
  attendableCount?: number;
  isDisqualified?: boolean;
  explanation?: Array<{ icon?: string; text: string }>;
  rank?: number;
  memberSatisfaction?: Record<string, number>;
}

export interface PlanData {
  id: string;
  ideaId: string;
  title: string;
  startAt?: any;
  venue?: { name?: string; address?: string };
  costPerHead: number;
  totalCost?: number;
  splitType?: string;
  fitScore: number;
  explanation?: Array<{ icon?: string; text: string }>;
  status: string;
  rsvpSummary?: { in: number; maybe: number; out: number; pending: number };
  paymentSummary?: { collected: number; paidCount: number; pendingCount: number };
}

export interface AvailabilitySlot {
  start?: any;
  end?: any;
  level: "free" | "maybe";
}

export interface AvailabilityData {
  id: string;
  userId: string;
  slots: AvailabilitySlot[];
  sourceText?: string;
}

export interface VoteData {
  id: string;
  userId: string;
  rankedIdeaIds: string[];
  vetoIdeaIds?: string[];
}

export interface ConstraintData {
  id: string;
  userId: string;
  type: string;
  operator: string;
  value: any;
  strength: "hard" | "soft";
  sourceText: string;
  visibility: "private" | "group";
}

export interface PaymentItem {
  id: string;
  userId: string;
  payeeId?: string;
  amount: number;
  currency?: string;
  status: "pending" | "requested" | "marked_paid" | "paid" | "confirmed";
}

export interface RsvpItem {
  id: string;
  userId: string;
  status: "in" | "maybe" | "out" | "pending";
  note?: string;
}

// ---------------- Realtime Listeners ----------------

export function subscribeToEvent(
  eventId: string,
  onData: (event: EventData | null) => void,
  onError?: (err: Error) => void
): Unsubscribe {
  const ref = doc(db, "events", eventId);
  return onSnapshot(
    ref,
    (snap) => {
      if (snap.exists()) {
        onData({ id: snap.id, ...(snap.data() as any) });
      } else {
        onData(null);
      }
    },
    (err) => {
      if (onError) onError(err);
      else console.warn(`Error subscribing to event ${eventId}:`, err);
    }
  );
}

export function subscribeToParticipants(
  eventId: string,
  onData: (items: ParticipantData[]) => void
): Unsubscribe {
  const ref = collection(db, "events", eventId, "participants");
  return onSnapshot(
    ref,
    (snap) => {
      const items: ParticipantData[] = [];
      snap.forEach((d) => items.push({ id: d.id, ...(d.data() as any) }));
      onData(items);
    },
    (err) => console.warn(`Error subscribing to participants:`, err)
  );
}

export function subscribeToIdeas(
  eventId: string,
  onData: (items: IdeaData[]) => void
): Unsubscribe {
  const ref = collection(db, "events", eventId, "ideas");
  return onSnapshot(
    ref,
    (snap) => {
      const items: IdeaData[] = [];
      snap.forEach((d) => items.push({ id: d.id, ...(d.data() as any) }));
      onData(items);
    },
    (err) => console.warn(`Error subscribing to ideas:`, err)
  );
}

export function subscribeToScores(
  eventId: string,
  onData: (items: ScoreData[]) => void
): Unsubscribe {
  const ref = collection(db, "events", eventId, "scores");
  return onSnapshot(
    ref,
    (snap) => {
      const items: ScoreData[] = [];
      snap.forEach((d) => items.push({ id: d.id, ...(d.data() as any) }));
      onData(items);
    },
    (err) => console.warn(`Error subscribing to scores:`, err)
  );
}

export function subscribeToPlans(
  eventId: string,
  onData: (items: PlanData[]) => void
): Unsubscribe {
  const ref = collection(db, "events", eventId, "plans");
  return onSnapshot(
    ref,
    (snap) => {
      const items: PlanData[] = [];
      snap.forEach((d) => items.push({ id: d.id, ...(d.data() as any) }));
      onData(items);
    },
    (err) => console.warn(`Error subscribing to plans:`, err)
  );
}

export function subscribeToVotes(
  eventId: string,
  onData: (items: VoteData[]) => void
): Unsubscribe {
  const ref = collection(db, "events", eventId, "votes");
  return onSnapshot(
    ref,
    (snap) => {
      const items: VoteData[] = [];
      snap.forEach((d) => items.push({ id: d.id, ...(d.data() as any) }));
      onData(items);
    },
    (err) => console.warn(`Error subscribing to votes:`, err)
  );
}

export function subscribeToAvailability(
  eventId: string,
  onData: (items: AvailabilityData[]) => void
): Unsubscribe {
  const ref = collection(db, "events", eventId, "availability");
  return onSnapshot(
    ref,
    (snap) => {
      const items: AvailabilityData[] = [];
      snap.forEach((d) => items.push({ id: d.id, ...(d.data() as any) }));
      onData(items);
    },
    (err) => console.warn(`Error subscribing to availability:`, err)
  );
}

export function subscribeToConstraints(
  eventId: string,
  onData: (items: ConstraintData[]) => void
): Unsubscribe {
  const ref = collection(db, "events", eventId, "constraints");
  return onSnapshot(
    ref,
    (snap) => {
      const items: ConstraintData[] = [];
      snap.forEach((d) => items.push({ id: d.id, ...(d.data() as any) }));
      onData(items);
    },
    (err) => console.warn(`Error subscribing to constraints:`, err)
  );
}

// ---------------- Fetch user's events ----------------

export function subscribeToUserEvents(
  userId: string | null | undefined,
  onData: (events: EventData[]) => void
): Unsubscribe {
  const eventsRef = collection(db, "events");
  
  if (!userId) {
    // If not logged in, attempt reading all events (if allowed) or empty
    return onSnapshot(
      eventsRef,
      (snap) => {
        const list: EventData[] = [];
        snap.forEach((d) => list.push({ id: d.id, ...(d.data() as any) }));
        onData(list);
      },
      () => onData([])
    );
  }

  // Try querying where participantIds contains userId or organizerId == userId
  const qOrganizer = query(eventsRef, where("organizerId", "==", userId));
  return onSnapshot(
    qOrganizer,
    (snap) => {
      const list: EventData[] = [];
      snap.forEach((d) => list.push({ id: d.id, ...(d.data() as any) }));
      
      // Also try general query if permitted
      if (list.length === 0) {
        getDocs(eventsRef).then((allSnap) => {
          const allList: EventData[] = [];
          allSnap.forEach((d) => {
            const data = d.data() as any;
            if (
              data.organizerId === userId ||
              (data.participantIds && data.participantIds.includes(userId)) ||
              d.id === "demo"
            ) {
              allList.push({ id: d.id, ...data });
            }
          });
          if (allList.length > 0) onData(allList);
        }).catch(() => {});
      } else {
        onData(list);
      }
    },
    (err) => {
      console.warn("Error subscribing to user events:", err);
      // Fallback: try reading events collection directly
      getDocs(eventsRef)
        .then((allSnap) => {
          const allList: EventData[] = [];
          allSnap.forEach((d) => allList.push({ id: d.id, ...(d.data() as any) }));
          onData(allList);
        })
        .catch(() => onData([]));
    }
  );
}

// ---------------- Mutations ----------------

export async function addIdeaToEvent(
  eventId: string,
  idea: { title: string; category?: string; estCostPerHead: number; proposedBy: string }
) {
  const ref = collection(db, "events", eventId, "ideas");
  return addDoc(ref, {
    title: idea.title,
    category: idea.category || "activity",
    estCostPerHead: idea.estCostPerHead,
    proposedBy: idea.proposedBy,
    status: "active",
    source: "member",
    createdAt: serverTimestamp(),
  });
}

export async function submitVote(
  eventId: string,
  userId: string,
  rankedIdeaIds: string[]
) {
  const ref = doc(db, "events", eventId, "votes", userId);
  return setDoc(ref, {
    userId,
    rankedIdeaIds,
    updatedAt: serverTimestamp(),
  }, { merge: true });
}

export async function submitPreferences(
  eventId: string,
  userId: string,
  sourceText: string,
  constraints: Array<{ type: string; operator: string; value: any; strength: "hard" | "soft" }>
) {
  const batchPromises = constraints.map((c) => {
    const colRef = collection(db, "events", eventId, "constraints");
    return addDoc(colRef, {
      userId,
      type: c.type,
      operator: c.operator,
      value: c.value,
      strength: c.strength,
      sourceText,
      visibility: "private",
      isActive: true,
      createdAt: serverTimestamp(),
    });
  });
  return Promise.all(batchPromises);
}
