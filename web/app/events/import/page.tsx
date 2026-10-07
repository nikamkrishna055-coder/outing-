import Link from "next/link";
import { AppHeader, AppShell } from "../../../components/app-shell";

export default function ImportPage() {
  return <AppShell>
    <AppHeader title="Import chat" subtitle="Turn a conversation into a plan in a few simple steps." />
    <main className="import-page">
      <Link className="back-link" href="/events/new">← Create event</Link>
      <h1>Turn your chat into a plan.</h1>
      <p>We only extract planning information — ideas, times and preferences.</p>
      <nav className="import-steps" aria-label="Import progress"><span className="active">1 · Upload</span><span>2 · Process</span><span>3 · Review</span><span>4 · Create</span></nav>
      <section className="upload-card">
        <span aria-hidden>↥</span>
        <h2>Drop your exported WhatsApp chat here</h2>
        <p>Upload a .txt file — it stays private to this plan.</p>
        <label className="button button-primary upload-button">Choose chat export<input type="file" accept=".txt,text/plain" /></label>
        <small>How to export a chat on Android or iPhone</small>
      </section>
      <section className="import-privacy"><b>⌑ Private by design</b><span>Your chat is processed only to find planning details. You review every extracted item before creating anything.</span></section>
    </main>
  </AppShell>;
}
