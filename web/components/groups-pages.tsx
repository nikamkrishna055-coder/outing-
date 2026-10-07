"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { useParams } from "next/navigation";
import { AppHeader, AppShell } from "./app-shell";
import { useAuth } from "./auth-provider";
import { subscribeToGroup, subscribeToGroupMembers, subscribeToMyEvents, subscribeToMyGroups, type Group, type GroupMember, type OutingEvent } from "../lib/firestore-data";

function initials(name: string) { return name.split(/\s+/).map((part) => part[0]).join("").slice(0, 2).toUpperCase() || "?"; }

export function GroupsPageContent() {
  const { user } = useAuth();
  const [groups, setGroups] = useState<Group[]>([]);
  const [error, setError] = useState("");
  useEffect(() => user ? subscribeToMyGroups(user.uid, setGroups, () => setError("Couldn’t load groups. Check the Firestore rules and try again.")) : undefined, [user]);

  return <AppShell><AppHeader title="Your groups" subtitle="The people you make plans with." />
    {error && <p className="form-error" role="alert">{error}</p>}
    <section className="group-grid">{groups.map((group) => <Link className="card group-card" href={`/groups/${group.id}`} key={group.id}><span>◒</span><h2>{group.name}</h2><p>{group.memberCount} {group.memberCount === 1 ? "member" : "members"}</p><small>{group.description || group.homeCity || "Your planning group"}</small></Link>)}
      <Link className="new-group-card" href="/groups/new">＋<b>Create a new group</b><span>Start one link, one plan at a time.</span></Link>
      {!groups.length && <p className="subtle">Your groups will appear here after you create one or join by invite.</p>}
    </section>
  </AppShell>;
}

export function GroupPageContent() {
  const { groupId } = useParams<{ groupId: string }>();
  const { user } = useAuth();
  const [group, setGroup] = useState<Group | null>(null);
  const [members, setMembers] = useState<GroupMember[]>([]);
  const [events, setEvents] = useState<OutingEvent[]>([]);
  const [error, setError] = useState("");
  useEffect(() => subscribeToGroup(groupId, setGroup, () => setError("Couldn’t load this group.")), [groupId]);
  useEffect(() => subscribeToGroupMembers(groupId, setMembers, () => setError("Couldn’t load group members.")), [groupId]);
  useEffect(() => user ? subscribeToMyEvents(user.uid, (allEvents) => setEvents(allEvents.filter((event) => event.groupId === groupId)), () => setError("Couldn’t load this group’s events.")) : undefined, [user, groupId]);

  if (!group) return <AppShell><AppHeader title="Group" subtitle={error || "Loading group…"} /><Link className="back-link" href="/groups">← Your groups</Link></AppShell>;
  return <AppShell><AppHeader title={group.name} subtitle={group.description || `${group.memberCount} members`} />
    <section className="group-cover-header"><div><span>◒</span><h2>{group.name}</h2><p>{group.description || group.homeCity || "Your planning group"}</p></div><div><div className="avatar-stack">{members.slice(0, 5).map((member) => <i className="avatar" key={member.uid}>{initials(member.displayName)}</i>)}</div><Link className="button button-primary" href={`/events/new?groupId=${group.id}`}>Plan a new event →</Link></div></section>
    <div className="tab-bar"><span>Active ({events.filter((item) => !["completed", "cancelled"].includes(item.status)).length})</span><Link href={`/groups/${group.id}/members`}>Members ({members.length})</Link>{group.ownerId === user?.uid && <Link href={`/groups/${group.id}/settings`}>Settings</Link>}</div>
    <section className="group-events">{events.map((event) => <Link className="card group-event" href={`/events/${event.id}`} key={event.id}><span>◒</span><div><b>{event.title}</b><small>{event.status.replaceAll("_", " ")} · {event.participantCount} participants</small></div>{event.topFitScore != null ? <i>{event.topFitScore}% fit</i> : <i>{event.status}</i>}</Link>)}{!events.length && <p className="subtle">No events in this group yet.</p>}</section>
  </AppShell>;
}

export function GroupMembersPageContent() {
  const { groupId } = useParams<{ groupId: string }>();
  const [group, setGroup] = useState<Group | null>(null);
  const [members, setMembers] = useState<GroupMember[]>([]);
  const [error, setError] = useState("");
  useEffect(() => subscribeToGroup(groupId, setGroup, () => setError("Couldn’t load this group.")), [groupId]);
  useEffect(() => subscribeToGroupMembers(groupId, setMembers, () => setError("Couldn’t load group members.")), [groupId]);
  return <AppShell><AppHeader title="Group members" subtitle={group?.name || "Loading group…"} />
    <section className="card members-card"><div className="card-top"><h2>Everyone in the group</h2><span>{members.length} members</span></div>{error && <p className="form-error" role="alert">{error}</p>}{members.map((member) => <div className="member-list-row" key={member.uid}><span className="avatar">{initials(member.displayName)}</span><b>{member.displayName}</b><span className={member.role === "owner" ? "role-organizer" : "role-member"}>{member.role}</span><span>{member.status}</span></div>)}{!members.length && !error && <p className="subtle">No members to show yet.</p>}</section>
  </AppShell>;
}
