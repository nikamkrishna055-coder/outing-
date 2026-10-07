"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect } from "react";
import { signOut } from "firebase/auth";
import { auth } from "../lib/firebase";
import { useAuth } from "./auth-provider";

type IconName = "home" | "groups" | "events" | "calendar" | "payments" | "import" | "bell" | "profile" | "settings" | "search" | "plus";

const nav: Array<[IconName, string, string]> = [
  ["home", "Dashboard", "/dashboard"],
  ["groups", "Groups", "/groups"],
  ["events", "Events", "/events"],
  ["calendar", "Calendar", "/calendar"],
  ["payments", "Payments", "/payments"],
];

function Icon({ name, size = 18 }: { name: IconName; size?: number }) {
  const paths: Record<IconName, React.ReactNode> = {
    home: <><path d="m3 10 9-7 9 7"/><path d="M5 9v11h14V9"/><path d="M9 20v-6h6v6"/></>,
    groups: <><circle cx="9" cy="8" r="3"/><circle cx="17" cy="9" r="2.5"/><path d="M3 20c.4-4 2.4-6 6-6s5.6 2 6 6"/><path d="M15 15c3.5 0 5.5 1.7 6 5"/></>,
    events: <><path d="M7 3v3M17 3v3M4 9h16"/><rect x="3" y="5" width="18" height="16" rx="3"/><path d="m8 14 2 2 5-5"/></>,
    calendar: <><path d="M7 3v3M17 3v3M4 9h16"/><rect x="3" y="5" width="18" height="16" rx="3"/><path d="M8 13h2M14 13h2M8 17h2"/></>,
    payments: <><rect x="3" y="5" width="18" height="14" rx="3"/><path d="M3 10h18M7 15h3"/></>,
    import: <><path d="M12 3v12m0-12 4 4m-4-4L8 7"/><path d="M5 13v6a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-6"/></>,
    bell: <><path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"/><path d="M10 21h4"/></>,
    profile: <><circle cx="12" cy="8" r="4"/><path d="M4 21c.7-5 3.3-7 8-7s7.3 2 8 7"/></>,
    settings: <><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1-2.8 2.8-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.6v.2h-4V21a1.7 1.7 0 0 0-1-1.6 1.7 1.7 0 0 0-1.9.3l-.1.1L4.2 17l.1-.1a1.7 1.7 0 0 0 .3-1.9A1.7 1.7 0 0 0 3 14H2.8v-4H3a1.7 1.7 0 0 0 1.6-1 1.7 1.7 0 0 0-.3-1.9L4.2 7 7 4.2l.1.1a1.7 1.7 0 0 0 1.9.3A1.7 1.7 0 0 0 10 3V2.8h4V3a1.7 1.7 0 0 0 1 1.6 1.7 1.7 0 0 0 1.9-.3l.1-.1L19.8 7l-.1.1a1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0 1.6 1h.2v4H21a1.7 1.7 0 0 0-1.6 1Z"/></>,
    search: <><circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/></>,
    plus: <path d="M12 5v14M5 12h14"/>,
  };
  return <svg aria-hidden viewBox="0 0 24 24" width={size} height={size} fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round">{paths[name]}</svg>;
}

export function AppShell({ children }: Readonly<{ children: React.ReactNode }>) {
  const pathname = usePathname();
  const router = useRouter();
  const { user, loading } = useAuth();
  useEffect(() => {
    if (!loading && !user) router.replace("/login");
  }, [loading, user, router]);

  if (loading || !user) return <main className="system-page"><p>{loading ? "Checking your account…" : "Taking you to sign in…"}</p></main>;

  const isActive = (label: string, href: string) => {
    if (label === "Dashboard") return pathname === href;
    if (label === "Groups") return pathname.startsWith("/groups");
    if (label === "Calendar") return pathname === "/calendar";
    if (label === "Payments") return pathname === "/payments" || pathname.endsWith("/payments");
    if (label === "Events") return pathname.startsWith("/events") && !pathname.endsWith("/availability") && !pathname.endsWith("/payments");
    return false;
  };

  return <div className="app-frame">
    <aside className="sidebar">
      <Link href="/" className="brand"><span className="brand-mark">◒</span>Agree<span>Go</span></Link>
      <span className="nav-section-label">MAIN MENU</span>
      <nav className="side-nav">{nav.map(([icon, label, href]) => <Link className={isActive(label, href) ? "active" : ""} href={href} key={label}><span className="side-icon"><Icon name={icon}/></span>{label}</Link>)}</nav>
      <span className="nav-section-label" style={{ marginTop: 28 }}>MORE</span>
      <nav className="side-nav">
        <Link className={pathname.startsWith("/events/import") ? "active" : ""} href="/events/import"><span className="side-icon"><Icon name="import"/></span>Import chat</Link>
        <Link className={pathname === "/profile" ? "active" : ""} href="/profile"><span className="side-icon"><Icon name="profile"/></span>Profile</Link>
      </nav>
      <div className="sidebar-bottom"><p>Bring the whole crew</p><span>One link is all your friends need to join.</span><Link href="/events/new" className="button button-primary">Invite friends</Link></div>
    </aside>
    <main className="workspace">{children}</main>
    <nav className="mobile-nav" aria-label="Mobile navigation">
      <Link className={pathname === "/dashboard" ? "active" : ""} href="/dashboard"><Icon name="home"/><span>Home</span></Link>
      <Link className={pathname.startsWith("/groups") ? "active" : ""} href="/groups"><Icon name="groups"/><span>Groups</span></Link>
      <Link className="mobile-create" href="/events/new" aria-label="Create event"><Icon name="plus" size={23}/></Link>
      <Link className={pathname.startsWith("/events") && !pathname.endsWith("/payments") ? "active" : ""} href="/events"><Icon name="events"/><span>Events</span></Link>
      <Link className={pathname === "/calendar" ? "active" : ""} href="/calendar"><Icon name="calendar"/><span>Calendar</span></Link>
      <Link className={pathname === "/payments" || pathname.endsWith("/payments") ? "active" : ""} href="/payments"><Icon name="payments"/><span>Payments</span></Link>
      <Link className={pathname === "/profile" ? "active" : ""} href="/profile"><Icon name="profile"/><span>Profile</span></Link>
    </nav>
  </div>;
}

export function AppHeader({ title, subtitle }: { title: string; subtitle: string }) {
  const { user } = useAuth();
  const displayName = user?.displayName || user?.email?.split("@")[0] || "Friend";
  const initials = displayName.slice(0, 2).toUpperCase();
  return <header className="app-header"><div className="header-copy"><span className="header-eyebrow">YOUR PLANS</span><h1>{title}</h1><p>{subtitle}</p></div><div className="header-tools"><label className="search-wrap"><input className="search" aria-label="Search" placeholder="Search anything"/><Icon name="search" size={16}/></label><button className="circle-tool" aria-label="Notifications"><Icon name="bell" size={17}/><i className="notice-dot" /></button><Link className="circle-tool" aria-label="Settings" href="/profile"><Icon name="settings" size={17}/></Link><div className="user-mini"><span className="avatar">{initials}</span><div><b>{displayName}</b><span>Signed in</span></div>{user && <button className="sign-out-mini" onClick={() => void signOut(auth)}>Sign out</button>}</div></div></header>;
}
