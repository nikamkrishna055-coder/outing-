import {
  collection,
  doc,
  onSnapshot,
  query,
  where,
  type DocumentData,
  type QueryDocumentSnapshot,
  type Unsubscribe,
} from "firebase/firestore";
import { db } from "./firebase";

export type Group = {
  id: string;
  name: string;
  description: string | null;
  ownerId: string;
  memberCount: number;
  memberIds: string[];
  inviteCode: string;
  homeCity?: string | null;
  createdAt?: unknown;
  updatedAt?: unknown;
};

export type GroupMember = {
  uid: string;
  displayName: string;
  avatarUrl: string | null;
  role: "owner" | "admin" | "member";
  status: "active" | "left" | "removed";
  joinedVia: "created" | "invite_link" | "qr_code" | "chat_import";
  joinedAt?: unknown;
};

export type OutingEvent = {
  id: string;
  groupId: string;
  title: string;
  description: string | null;
  organizerId: string;
  status: "draft" | "voting" | "locked" | "completed" | "cancelled";
  createdFrom: "manual" | "one_sentence_prompt" | "chat_import";
  participantIds: string[];
  participantCount: number;
  locationHint: string | null;
  dateRange?: { start?: unknown; end?: unknown } | null;
  currency: string;
  lockedPlanId?: string | null;
  topIdeaId?: string | null;
  topFitScore?: number | null;
  createdAt?: unknown;
  updatedAt?: unknown;
};

function withId<T>(snapshot: QueryDocumentSnapshot<DocumentData>): T & { id: string } {
  return { id: snapshot.id, ...snapshot.data() } as T & { id: string };
}

export function toDate(value: unknown): Date | null {
  if (value instanceof Date) return Number.isNaN(value.getTime()) ? null : value;
  if (value && typeof value === "object" && "toDate" in value && typeof value.toDate === "function") {
    const date = value.toDate();
    return date instanceof Date && !Number.isNaN(date.getTime()) ? date : null;
  }
  return null;
}

function newestFirst<T extends { updatedAt?: unknown; createdAt?: unknown }>(items: T[]): T[] {
  return items.sort((left, right) =>
    (toDate(right.updatedAt ?? right.createdAt)?.getTime() ?? 0) -
    (toDate(left.updatedAt ?? left.createdAt)?.getTime() ?? 0));
}

export function subscribeToMyGroups(uid: string, callback: (groups: Group[]) => void, onError: (error: Error) => void): Unsubscribe {
  const groupsQuery = query(collection(db, "groups"), where("memberIds", "array-contains", uid));
  return onSnapshot(groupsQuery, (snapshot) => callback(newestFirst(snapshot.docs.map((item) => withId<Group>(item)))), onError);
}

export function subscribeToMyEvents(uid: string, callback: (events: OutingEvent[]) => void, onError: (error: Error) => void): Unsubscribe {
  const eventsQuery = query(collection(db, "events"), where("participantIds", "array-contains", uid));
  return onSnapshot(eventsQuery, (snapshot) => callback(newestFirst(snapshot.docs.map((item) => withId<OutingEvent>(item)))), onError);
}

export function subscribeToGroup(groupId: string, callback: (group: Group | null) => void, onError: (error: Error) => void): Unsubscribe {
  return onSnapshot(doc(db, "groups", groupId), (snapshot) => callback(snapshot.exists() ? ({ id: snapshot.id, ...snapshot.data() } as Group) : null), onError);
}

export function subscribeToGroupMembers(groupId: string, callback: (members: GroupMember[]) => void, onError: (error: Error) => void): Unsubscribe {
  return onSnapshot(collection(db, "groups", groupId, "members"), (snapshot) => callback(snapshot.docs.map((item) => ({ uid: item.id, ...item.data() } as GroupMember))), onError);
}

export function subscribeToEvent(eventId: string, callback: (event: OutingEvent | null) => void, onError: (error: Error) => void): Unsubscribe {
  return onSnapshot(doc(db, "events", eventId), (snapshot) => callback(snapshot.exists() ? ({ id: snapshot.id, ...snapshot.data() } as OutingEvent) : null), onError);
}

export function errorMessage(error: unknown, fallback = "Something went wrong. Please try again.") {
  if (error instanceof Error && error.message) return error.message;
  return fallback;
}
