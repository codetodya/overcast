"use client";

import { useEffect, useState } from "react";
import { useParams } from "next/navigation";
import AuthGuard from "@/components/ui/auth-guard";
import { getLeaderboard, getGroup } from "@/lib/api";
import type { LeaderboardEntry, Group } from "@/lib/types";

const SEEDED_MATCH_ID = "WC2026-FINAL-001";

function LeaderboardView() {
  const { groupId } = useParams<{ groupId: string }>();
  const [entries, setEntries] = useState<LeaderboardEntry[]>([]);
  const [group, setGroup] = useState<Group | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    Promise.all([
      getLeaderboard(groupId, SEEDED_MATCH_ID),
      getGroup(groupId),
    ])
      .then(([e, g]) => {
        setEntries(e);
        setGroup(g);
      })
      .catch(() => {})
      .finally(() => setLoading(false));
  }, [groupId]);

  useEffect(() => {
    const timer = setInterval(() => {
      getLeaderboard(groupId, SEEDED_MATCH_ID)
        .then(setEntries)
        .catch(() => {});
    }, 30_000);
    return () => clearInterval(timer);
  }, [groupId]);

  if (loading) {
    return <p className="text-gray-400">Loading leaderboard...</p>;
  }

  const medalColors = ["text-yellow-400", "text-gray-300", "text-amber-600"];

  return (
    <div className="space-y-6">
      <h1 className="text-2xl font-bold">
        Leaderboard{group ? ` - ${group.name}` : ""}
      </h1>

      {entries.length >= 3 && (
        <div className="flex items-end justify-center gap-4 py-6">
          {[1, 0, 2].map((idx) => {
            const entry = entries[idx];
            const heights = ["h-32", "h-24", "h-20"];
            const order = [1, 0, 2];
            return (
              <div key={entry.user_id} className="flex flex-col items-center">
                <div className="mb-2 flex h-12 w-12 items-center justify-center rounded-full bg-gray-800 text-lg font-bold">
                  {entry.display_name.charAt(0).toUpperCase()}
                </div>
                <p className="mb-1 text-sm font-medium">{entry.display_name}</p>
                <p className={`text-lg font-bold ${medalColors[order[idx]]}`}>
                  {entry.total_points} pts
                </p>
                <div
                  className={`mt-2 w-24 rounded-t-lg ${
                    idx === 1
                      ? "bg-yellow-500/20"
                      : idx === 0
                        ? "bg-gray-500/20"
                        : "bg-amber-500/20"
                  } ${heights[order[idx]]}`}
                />
              </div>
            );
          })}
        </div>
      )}

      <div className="rounded-xl border border-gray-800 bg-gray-900">
        {entries.length === 0 ? (
          <p className="p-8 text-center text-gray-400">No entries yet</p>
        ) : (
          entries.map((entry) => (
            <div
              key={entry.user_id}
              className="flex items-center justify-between border-b border-gray-800 px-6 py-4 last:border-0"
            >
              <div className="flex items-center gap-4">
                <span
                  className={`w-8 text-center text-lg font-bold ${
                    entry.rank <= 3 ? medalColors[entry.rank - 1] : "text-gray-500"
                  }`}
                >
                  {entry.rank}
                </span>
                <div className="flex h-10 w-10 items-center justify-center rounded-full bg-gray-800 text-sm font-bold">
                  {entry.display_name.charAt(0).toUpperCase()}
                </div>
                <span className="font-medium">{entry.display_name}</span>
              </div>
              <span className="text-lg font-bold text-emerald-400">
                {entry.total_points} pts
              </span>
            </div>
          ))
        )}
      </div>
    </div>
  );
}

export default function Leaderboard() {
  return (
    <AuthGuard>
      <LeaderboardView />
    </AuthGuard>
  );
}
