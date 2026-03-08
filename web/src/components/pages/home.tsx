"use client";

import { useEffect } from "react";
import { useRouter } from "next/navigation";
import { useAuth } from "@/lib/auth-context";
import Navbar from "@/components/ui/navbar";

function HomeContent() {
  const { user, loading } = useAuth();
  const router = useRouter();

  useEffect(() => {
    if (!loading && !user) {
      router.replace("/login");
    }
  }, [user, loading, router]);

  if (loading) {
    return (
      <div className="flex h-screen items-center justify-center">
        <div className="h-8 w-8 animate-spin rounded-full border-2 border-emerald-500 border-t-transparent" />
      </div>
    );
  }

  if (!user) return null;

  return (
    <>
      <Navbar />
      <main className="mx-auto max-w-4xl px-4 py-8">
        <h1 className="mb-6 text-2xl font-bold">Dashboard</h1>
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <a
            href="/matches"
            className="rounded-xl border border-gray-800 bg-gray-900 p-6 transition hover:border-emerald-600"
          >
            <h2 className="mb-2 text-lg font-semibold">Matches</h2>
            <p className="text-sm text-gray-400">View live and upcoming matches</p>
          </a>
          <a
            href="/groups"
            className="rounded-xl border border-gray-800 bg-gray-900 p-6 transition hover:border-emerald-600"
          >
            <h2 className="mb-2 text-lg font-semibold">Groups</h2>
            <p className="text-sm text-gray-400">Create or join prediction groups</p>
          </a>
        </div>
      </main>
    </>
  );
}

export default function Home() {
  return <HomeContent />;
}
