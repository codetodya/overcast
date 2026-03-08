"use client";

import { useEffect, useState } from "react";
import { useParams, useRouter } from "next/navigation";
import Link from "next/link";
import AuthGuard from "@/components/ui/auth-guard";
import { useAuth } from "@/lib/auth-context";
import { getGroup, getGroupMembers, leaveGroup, removeGroupMember } from "@/lib/api";
import type { Group, Member } from "@/lib/types";

function GroupDetailContent() {
  const { groupId } = useParams<{ groupId: string }>();
  const { user } = useAuth();
  const router = useRouter();
  const [group, setGroup] = useState<Group | null>(null);
  const [members, setMembers] = useState<Member[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    Promise.all([getGroup(groupId), getGroupMembers(groupId)])
      .then(([g, m]) => {
        setGroup(g);
        setMembers(m);
      })
      .catch(() => {})
      .finally(() => setLoading(false));
  }, [groupId]);

  async function handleLeave() {
    if (!confirm("Leave this group?")) return;
    try {
      await leaveGroup(groupId);
      router.push("/groups");
    } catch {
      // ignore
    }
  }

  async function handleRemove(userId: string) {
    if (!confirm("Remove this member?")) return;
    try {
      await removeGroupMember(groupId, userId);
      setMembers((prev) => prev.filter((m) => m.user_id !== userId));
    } catch {
      // ignore
    }
  }

  if (loading) {
    return <p className="text-gray-400">Loading group...</p>;
  }

  if (!group) {
    return <p className="text-red-400">Group not found</p>;
  }

  const isHost = group.created_by === user?.id;

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold">{group.name}</h1>
          <p className="mt-1 text-sm text-gray-400">
            Invite Code: <span className="font-mono text-emerald-400">{group.invite_code}</span>
          </p>
        </div>
        <div className="flex gap-2">
          <Link
            href={`/leaderboard/${groupId}`}
            className="rounded-lg border border-gray-700 px-4 py-2 text-sm transition hover:border-emerald-600"
          >
            Leaderboard
          </Link>
          {!isHost && (
            <button
              onClick={handleLeave}
              className="rounded-lg border border-red-800 px-4 py-2 text-sm text-red-400 transition hover:bg-red-900/30"
            >
              Leave
            </button>
          )}
        </div>
      </div>

      <div className="rounded-xl border border-gray-800 bg-gray-900 p-6">
        <h2 className="mb-4 text-lg font-semibold">
          Members ({members.length})
        </h2>
        <div className="space-y-2">
          {members.map((member) => (
            <div
              key={member.user_id}
              className="flex items-center justify-between rounded-lg bg-gray-800 px-4 py-3"
            >
              <div className="flex items-center gap-3">
                <div className="flex h-8 w-8 items-center justify-center rounded-full bg-emerald-600 text-sm font-bold">
                  {member.display_name.charAt(0).toUpperCase()}
                </div>
                <div>
                  <p className="text-sm font-medium">{member.display_name}</p>
                  <p className="text-xs text-gray-400">{member.role}</p>
                </div>
              </div>
              {isHost && member.user_id !== user?.id && (
                <button
                  onClick={() => handleRemove(member.user_id)}
                  className="text-xs text-red-400 hover:underline"
                >
                  Remove
                </button>
              )}
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

export default function GroupDetail() {
  return (
    <AuthGuard>
      <GroupDetailContent />
    </AuthGuard>
  );
}
