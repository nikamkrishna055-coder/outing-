"use client";

import { FirebaseApp, getApp, getApps, initializeApp } from "firebase/app";
import { getAnalytics, isSupported, type Analytics } from "firebase/analytics";
import { getAuth } from "firebase/auth";
import { getFirestore } from "firebase/firestore";

const firebaseConfig = {
  apiKey: "AIzaSyB--aYxAuxvGveOj2pTvFW9tDontZKSpZw",
  authDomain: "codeastra-927b0.firebaseapp.com",
  projectId: "codeastra-927b0",
  storageBucket: "codeastra-927b0.firebasestorage.app",
  messagingSenderId: "1062232639653",
  appId: "1:1062232639653:web:81dd726bad89e43c4d254c",
  measurementId: "G-JEN7RRDVLH",
};

const app: FirebaseApp = getApps().length ? getApp() : initializeApp(firebaseConfig);

export const auth = getAuth(app);
export const db = getFirestore(app);

export async function initializeAnalytics(): Promise<Analytics | null> {
  if (typeof window === "undefined" || !(await isSupported())) return null;
  return getAnalytics(app);
}
