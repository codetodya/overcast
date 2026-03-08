"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import AuthGuard from "@/components/ui/auth-guard";
import { listGroups, createGroup } from "@/lib/api";
import type { Group } from "@/lib/types";

function GroupsList() {
  const [groups, setGroups] = useState<Group[]>([]);
  const [loading, setLoading] = useState(true);
  const [showCreate, setShowCreate] = useState(false);
  const [newName, setNewName] = useState("");
  const [creating, setCreating] = useState(false);

  useEffect(() => {
    loadGroups();
  }, []);

  function loadGroups() {
    setLoading(true);
    listGroups()
      .then(setGroups)
      .catch(() => setGroups([]))
      .finally(() => setLoading(false));
  }

  async function handleCreate(e: React.FormEvent) {
    e.preventDefault();
    if (!newName.trim()) return;
    setCreating(true);
    try {
      await createGroup(newName.trim());
      setNewName("");
      setShowCreate(false);
      loadGroups();
    } catch {
      // ignore
    } finally {
      setCreating(false);
    }
  }

  if (loading) {
    return <p className="text-gray-400">Loading groups...</p>;
  }

  return (
    <div className="space-y-4">
      <div className="flex items-center justify-between">
        <h1 className="text-2xl font-bold">Groups</h1>
        <div className="flex gap-2">
          <Link
            href="/groups/join"
            className="rounded-lg border border-gray-700 px-4 py-2 text-sm transition hover:border-emerald-600"
          >
            Join Group
          </Link>
          <button
            onClick={() => setShowCreate(!showCreate)}
            className="rounded-lg bg-emerald-600 px-4 py-2 text-sm font-semibold transition hover:bg-emerald-500"
          >
            Create Group
          </button>
        </div>
      </div>

      {showCreate && (
        <form
          onSubmit={handleCreate}
          className="flex gap-3 rounded-xl border border-gray-800 bg-gray-900 p-4"
        >
          <input
            type="text"
            placeholder="Group name"
            value={newName}
            onChange={(e) => setNewName(e.target.value)}
            required
            className="flex-1 rounded-lg border border-gray-700 bg-gray-800 px-3 py-2 text-sm focus:border-emerald-500 focus:outline-none"
          />
          <button
            type="submit"
            disabled={creating}
            className="rounded-lg bg-emerald-600 px-4 py-2 text-sm font-semibold transition hover:bg-emerald-500 disabled:opacity-50"
          >
            {creating ? "..." : "Create"}
          </button>
        </form>
      )}

      {groups.length === 0 ? (
        <div className="rounded-xl border border-gray-800 bg-gray-900 p-8 text-center text-gray-400">
          No groups yet. Create one or join with an invite code.
        </div>
      ) : (
        <div className="grid gap-4">
          {groups.map((group) => (
            <Link
              key={group.id}
              href={`/groups/${group.id}`}
              className="rounded-xl border border-gray-800 bg-gray-900 p-6 transition hover:border-emerald-600"
            >
              <h2 className="text-lg font-semibold">{group.name}</h2>
              <div className="mt-2 flex gap-4 text-sm text-gray-400">
                <span>Code: {group.invite_code}</span>
                <span>Created {new Date(group.created_at).toLocaleDateString()}</span>
              </div>
            </Link>
          ))}
        </div>
      )}
    </div>
  );
}

export default function Groups() {
  return (
    <AuthGuard>
      <GroupsList />
    </AuthGuard>
  );
}
