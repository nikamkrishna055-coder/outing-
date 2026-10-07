import Link from "next/link";
export default function NotFound() { return <main className="system-page"><b>404</b><h1>We couldn’t find that plan.</h1><p>It may have been moved, expired, or never existed in the first place.</p><Link href="/dashboard" className="button button-primary">Back to dashboard →</Link></main> }
