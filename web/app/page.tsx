import Link from "next/link";

const plans = [
  { name: "Rooftop cinema & dinner", time: "Saturday · 6:30 PM", cost: "₹650–₹900", fit: "96%", icon: "🎬", tone: "lavender" },
  { name: "Bowling at Strike", time: "Sunday · 5:00 PM", cost: "₹550–₹750", fit: "88%", icon: "🎳", tone: "blue" },
  { name: "Pottery & coffee", time: "Saturday · 4:00 PM", cost: "₹700–₹950", fit: "82%", icon: "🏺", tone: "peach" },
];

export default function Home() {
  return (
    <main className="marketing-page">
      <nav className="marketing-nav">
        <Link href="/" className="brand"><span className="brand-mark">◒</span>out<span>ing</span></Link>
        <div className="nav-links"><a href="#how">How it works</a><Link href="/dashboard">Login</Link><Link href="/dashboard" className="button button-primary">Get started <span>→</span></Link></div>
      </nav>

      <section className="hero-section">
        <div className="eyebrow"><span className="spark">✦</span> GROUP PLANNING, FINALLY CALM</div>
        <h1>Make plans everyone<br />actually <em>loves.</em></h1>
        <p className="hero-copy">Outing turns a noisy group chat into one plan that fits everyone — time, taste, budget and all.</p>
        <div className="planner-box">
          <div className="planner-label">✦ Plan our next outing</div>
          <div className="planner-input-row"><span>My friends want a relaxed Saturday evening under ₹900…</span><Link href="/events/demo/plan" className="send-button" aria-label="Generate plans">↑</Link></div>
          <div className="example-row"><span>Try one:</span><button>&ldquo;Something outdoors this Sunday&rdquo;</button><button>&ldquo;Birthday dinner for 6&rdquo;</button></div>
        </div>
        <div className="hero-actions"><Link className="button button-primary large" href="/events/new">Plan an outing <span>→</span></Link><Link className="button button-secondary large" href="/events/new">◌ &nbsp; Import WhatsApp chat</Link></div>
      </section>

      <section className="preview-section">
        <div className="section-kicker">YOUR GROUP, IN SYNC</div>
        <div className="section-heading-row"><h2>Three ways to make<br />this weekend count.</h2><p>We look at what everyone wants,<br />then make the trade-offs clear.</p></div>
        <div className="landing-plan-grid">
          {plans.map((plan, i) => <article key={plan.name} className={`landing-plan ${i === 0 ? "featured" : ""}`}>
            <div className={`plan-art ${plan.tone}`}><span>{plan.icon}</span>{i === 0 && <b>Best fit</b>}</div>
            <div className="plan-card-top"><span className="muted-label">PLAN {String.fromCharCode(65 + i)}</span><span className="small-score">{plan.fit} fit</span></div>
            <h3>{plan.name}</h3><p>{plan.time}</p>
            <div className="plan-meta"><strong>{plan.cost}</strong><span>⌖ 18 min away</span></div>
            <Link href="/events/demo/plan" className="plan-link">See why it works <span>→</span></Link>
          </article>)}
        </div>
      </section>

      <section id="how" className="how-section">
        <div><span className="section-kicker">HOW IT WORKS</span><h2>Less back-and-forth.<br /><em>More going out.</em></h2></div>
        <div className="steps-list">
          {[["01", "Share the vibe", "Drop in a thought, an idea or your chaotic chat."], ["02", "Everyone weighs in", "Friends add what works for them — privately."], ["03", "Get the fair call", "A clear recommendation, plus the why behind it."], ["04", "Lock it in", "Confirm, split the cost, and send the plan."]].map(([num, title, copy]) => <div className="how-step" key={num}><span>{num}</span><div><h3>{title}</h3><p>{copy}</p></div></div>)}
        </div>
      </section>

      <section className="closing-cta"><div><span className="section-kicker light">NO MORE &ldquo;SO WHAT&apos;S THE PLAN?&rdquo;</span><h2>Your next great<br />outing is waiting.</h2></div><Link href="/events/new" className="button button-primary large">Start planning <span>→</span></Link></section>
      <footer><span className="brand"><span className="brand-mark">◒</span>out<span>ing</span></span><span>Made for friends who want to actually meet up.</span><span>© 2026 Outing</span></footer>
    </main>
  );
}
