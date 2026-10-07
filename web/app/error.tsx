"use client";
export default function Error({ reset }: { error: Error & { digest?: string }; reset: () => void }) { return <main className="system-page"><b>!</b><h1>That didn’t go to plan.</h1><p>Try again — your group’s information is still safe.</p><button className="button button-primary" onClick={reset}>Try again</button></main> }
