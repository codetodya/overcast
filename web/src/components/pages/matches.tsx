"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import AuthGuard from "@/components/ui/auth-guard";
import { listMatches } from "@/lib/api";
import type { Match } from "@/lib/types";

function StatusBadge({ status }: { status: string }) {
  const normalized = status.toUpperCase();
  const colors: Record<string, string> = {
    LIVE: "bg-red-500/20 text-red-400",
    SCHEDULED: "bg-blue-500/20 text-blue-400",
    COMPLETED: "bg-gray-500/20 text-gray-400",
    TOSS: "bg-yellow-500/20 text-yellow-400",
    INNINGS_BREAK: "bg-orange-500/20 text-orange-400",
  };

  return (
    <span
      className={`rounded-full px-3 py-1 text-xs font-medium ${colors[normalized] || "bg-gray-700 text-gray-300"}`}
    >
      {normalized}
    </span>
  );
}

function MatchesList() {
  const [matches, setMatches] = useState<Match[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    listMatches()
      .then(setMatches)
      .catch(() => setMatches([]))
      .finally(() => setLoading(false));
  }, []);

  if (loading) {
    return <p className="text-gray-400">Loading matches...</p>;
  }

  if (matches.length === 0) {
    return (
      <div className="rounded-xl border border-gray-800 bg-gray-900 p-8 text-center text-gray-400">
        No matches available
      </div>
    );
  }

  return (
    <div className="grid gap-4">
      {matches.map((match) => (
        <Link
          key={match.id}
          href={`/matches/${match.id}`}
          className="rounded-xl border border-gray-800 bg-gray-900 p-6 transition hover:border-emerald-600"
        >
          <div className="mb-2 flex items-center justify-between">
            <span className="text-lg font-semibold">
              {match.team_a} vs {match.team_b}
            </span>
            <StatusBadge status={match.status} />
          </div>
          <div className="flex gap-4 text-sm text-gray-400">
            <span>{match.venue}</span>
            <span>{match.format}</span>
            <span>{new Date(match.start_time).toLocaleDateString()}</span>
          </div>
        </Link>
      ))}
    </div>
  );
}

export default function Matches() {
  return (
    <AuthGuard>
      <h1 className="mb-6 text-2xl font-bold">Matches</h1>
      <MatchesList />
    </AuthGuard>
  );
}
