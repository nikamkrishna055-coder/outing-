import Link from "next/link";

export default function Home() {
  return (
    <main className="marketing-page">
      <nav className="marketing-nav">
        <Link href="/" className="brand"><span className="brand-mark">◒</span>Agree<span>Go</span></Link>
        <div className="nav-links"><a href="#how">How it works</a><Link href="/login">Login</Link><Link href="/login" className="button button-primary">Get started <span>→</span></Link></div>
      </nav>

      <section className="hero-section">
        <div className="eyebrow"><span className="spark">✦</span> GROUP PLANNING, FINALLY CALM</div>
        <h1>Make plans everyone<br />actually <em>loves.</em></h1>
        <p className="hero-copy">AgreeGo turns a noisy group chat into one plan that fits everyone — time, taste, budget and all.</p>
        <div className="planner-box">
          <div className="planner-label">✦ Plan our next outing</div>
          <div className="planner-input-row"><span>Sign in to start planning with your group</span><Link href="/login" className="send-button" aria-label="Sign in">→</Link></div>
          <div className="example-row"><span>Your data:</span><span>Groups, ideas and event preferences saved to Firestore.</span></div>
        </div>
        <div className="hero-actions"><Link className="button button-primary large" href="/events/new">Plan an outing <span>→</span></Link><Link className="button button-secondary large" href="/events/new">◌ &nbsp; Import WhatsApp chat</Link></div>
      </section>

      <section className="preview-section">
        <div className="section-kicker">YOUR GROUP, IN SYNC</div>
        <div className="section-heading-row"><h2>Make a plan<br />that works for everyone.</h2><p>Bring your people together, save preferences privately, and keep event details in one shared place.</p></div>
        <div className="landing-plan-grid"><article className="landing-plan featured"><div className="plan-art lavender"><span>👥</span></div><h3>Create a group</h3><p>Keep friends and recurring outings together.</p></article><article className="landing-plan"><div className="plan-art blue"><span>✦</span></div><h3>Collect ideas</h3><p>Give everyone a place to suggest what to do.</p></article><article className="landing-plan"><div className="plan-art peach"><span>✓</span></div><h3>Make the call</h3><p>Use a shared event workspace to settle on a plan.</p></article></div>
      </section>

      <section id="how" className="how-section">
        <div><span className="section-kicker">HOW IT WORKS</span><h2>Less back-and-forth.<br /><em>More going out.</em></h2></div>
        <div className="steps-list">
          {[["01", "Share the vibe", "Drop in a thought, an idea or your chaotic chat."], ["02", "Everyone weighs in", "Friends add what works for them — privately."], ["03", "Get the fair call", "A clear recommendation, plus the why behind it."], ["04", "Lock it in", "Confirm, split the cost, and send the plan."]].map(([num, title, copy]) => <div className="how-step" key={num}><span>{num}</span><div><h3>{title}</h3><p>{copy}</p></div></div>)}
        </div>
      </section>

      <section className="closing-cta"><div><span className="section-kicker light">NO MORE &ldquo;SO WHAT&apos;S THE PLAN?&rdquo;</span><h2>Your next great<br />outing is waiting.</h2></div><Link href="/events/new" className="button button-primary large">Start planning <span>→</span></Link></section>
      <footer><span className="brand"><span className="brand-mark">◒</span>Agree<span>Go</span></span><span>Made for friends who want to actually meet up.</span><span>© 2026 AgreeGo</span></footer>
    </main>
  );
}
