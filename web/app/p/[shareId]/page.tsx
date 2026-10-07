import Link from "next/link";

export default function PublicPlanPage() {
  return <main className="public-plan-page"><Link href="/" className="brand"><span className="brand-mark">◒</span>Agree<span>Go</span></Link><section className="public-plan-card"><div className="public-art">◒</div><span className="category-badge">Shared plan</span><h1>Plan unavailable</h1><p>This share link doesn’t point to a published plan.</p></section><p className="public-footer">Planned with <b>AgreeGo</b> · <Link href="/login">Sign in →</Link></p></main>;
}
