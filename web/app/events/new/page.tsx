import Link from "next/link";
import { EventCreator } from "../../../components/event-creator";

export default function NewEventPage() {
  return <main className="new-event"><Link className="back-link" href="/dashboard">← Back to dashboard</Link><h1>Create an event</h1><p>Choose how you want to begin. You can change every detail before you invite anyone.</p>
    <div className="start-options"><section className="start-option"><span className="option-icon">✦</span><h2>Describe it</h2><p>Start an event for your group with a short description.</p></section><section className="start-option"><span className="option-icon">✎</span><h2>Add details later</h2><p>Set preferences and availability after creating the event.</p></section><section className="start-option"><span className="option-icon">◌</span><h2>Group workspace</h2><p>Keep the event connected to one of your groups.</p></section></div>
    <section className="card describe-card"><h2>What are you planning?</h2><EventCreator/></section>
  </main>;
}
