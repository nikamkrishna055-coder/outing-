import Link from "next/link";
import { EventCreator } from "../../../components/event-creator";

export default function NewEventPage() {
  return <main className="new-event"><Link className="back-link" href="/dashboard">← Back to dashboard</Link><h1>Create an event</h1><p>Choose how you want to begin. You can change every detail before you invite anyone.</p>
    <div className="start-options"><section className="start-option"><span className="option-icon">✦</span><h2>Describe it</h2><p>One sentence is enough. We’ll turn your idea into options and a first plan.</p></section><section className="start-option"><span className="option-icon">✎</span><h2>Start manually</h2><p>Set the group, dates, budget and response deadline yourself.</p></section><section className="start-option"><span className="option-icon">◌</span><h2>Import WhatsApp chat</h2><p>Bring in the conversation and let us find ideas, times and constraints.</p></section></div>
    <section className="card describe-card"><h2>Tell us the vibe</h2><EventCreator/></section>
  </main>;
}
