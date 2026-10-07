import type { Metadata } from "next";
import { Geist } from "next/font/google";
import "./globals.css";
import "./calendar-payments.css";
import { AuthProvider } from "../components/auth-provider";

const geist = Geist({ variable: "--font-geist", subsets: ["latin"] });

export const metadata: Metadata = {
  title: "AgreeGo — Plan better together",
  description: "The calmer way to make plans with friends.",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return <html lang="en" className={geist.variable} data-scroll-behavior="smooth"><body><AuthProvider>{children}</AuthProvider></body></html>;
}
