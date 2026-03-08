"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import AuthGuard from "@/components/ui/auth-guard";
import { joinGroup } from "@/lib/api";

function JoinGroupForm() {
  const router = useRouter();
  const [inviteCode, setInviteCode] = useState("");
  const [groupId, setGroupId] = useState("");
  const [error, setError] = useState("");
  const [submitting, setSubmitting] = useState(false);

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError("");
    setSubmitting(true);
    try {
      await joinGroup(groupId, inviteCode);
      router.push(`/groups/${groupId}`);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to join group");
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <div className="mx-auto max-w-md">
      <h1 className="mb-6 text-2xl font-bold">Join Group</h1>

      <form
        onSubmit={handleSubmit}
        className="space-y-4 rounded-xl border border-gray-800 bg-gray-900 p-6"
      >
        {error && (
          <div className="rounded-lg bg-red-900/30 px-4 py-2 text-sm text-red-400">
            {error}
          </div>
        )}

        <label className="block">
          <span className="mb-1 block text-sm text-gray-400">Group ID</span>
          <input
            type="text"
            value={groupId}
            onChange={(e) => setGroupId(e.target.value)}
            required
            className="w-full rounded-lg border border-gray-700 bg-gray-800 px-3 py-2 text-sm focus:border-emerald-500 focus:outline-none"
          />
        </label>

        <label className="block">
          <span className="mb-1 block text-sm text-gray-400">Invite Code</span>
          <input
            type="text"
            value={inviteCode}
            onChange={(e) => setInviteCode(e.target.value.toUpperCase())}
            required
            maxLength={6}
            placeholder="ABC123"
            className="w-full rounded-lg border border-gray-700 bg-gray-800 px-3 py-2 text-sm uppercase tracking-widest focus:border-emerald-500 focus:outline-none"
          />
        </label>

        <button
          type="submit"
          disabled={submitting}
          className="w-full rounded-lg bg-emerald-600 py-2 text-sm font-semibold transition hover:bg-emerald-500 disabled:opacity-50"
        >
          {submitting ? "Joining..." : "Join Group"}
        </button>
      </form>
    </div>
  );
}

export default function JoinGroup() {
  return (
    <AuthGuard>
      <JoinGroupForm />
    </AuthGuard>
  );
}
