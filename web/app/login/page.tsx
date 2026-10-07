import Link from "next/link";
import { AuthForm } from "../../components/auth-form";
export default function LoginPage() { return <main className="auth-page"><Link href="/" className="brand"><span className="brand-mark">◒</span>Agree<span>Go</span></Link><section className="auth-card"><AuthForm/><small>By continuing, you agree to plan more and stress less.</small></section></main> }
