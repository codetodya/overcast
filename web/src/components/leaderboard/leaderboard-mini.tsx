"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { getLeaderboard } from "@/lib/api";
import type { LeaderboardEntry } from "@/lib/types";

interface Props {
  groupId: string;
  matchId: string;
}

export default function LeaderboardMini({ groupId, matchId }: Props) {
  const [entries, setEntries] = useState<LeaderboardEntry[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    getLeaderboard(groupId, matchId)
      .then(setEntries)
      .catch(() => setEntries([]))
      .finally(() => setLoading(false));
  }, [groupId, matchId]);

  // Refresh every 30s
  useEffect(() => {
    const timer = setInterval(() => {
      getLeaderboard(groupId, matchId)
        .then(setEntries)
        .catch(() => {});
    }, 30_000);
    return () => clearInterval(timer);
  }, [groupId, matchId]);

  if (loading) {
    return null;
  }

  const top5 = entries.slice(0, 5);

  return (
    <div className="rounded-xl border border-gray-800 bg-gray-900 p-6">
      <div className="mb-4 flex items-center justify-between">
        <h2 className="text-lg font-semibold">Leaderboard</h2>
        <Link
          href={`/leaderboard/${groupId}`}
          className="text-sm text-emerald-400 hover:underline"
        >
          View Full
        </Link>
      </div>
      {top5.length === 0 ? (
        <p className="text-sm text-gray-400">No entries yet</p>
      ) : (
        <div className="space-y-2">
          {top5.map((entry) => (
            <div
              key={entry.user_id}
              className="flex items-center justify-between rounded-lg bg-gray-800 px-4 py-2"
            >
              <div className="flex items-center gap-3">
                <span className="w-6 text-center text-sm font-bold text-gray-400">
                  {entry.rank}
                </span>
                <span className="text-sm">{entry.display_name}</span>
              </div>
              <span className="text-sm font-semibold text-emerald-400">
                {entry.total_points}
              </span>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
