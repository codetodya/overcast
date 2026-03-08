"use client";

import Link from "next/link";
import { useAuth } from "@/lib/auth-context";

export default function Navbar() {
  const { user, signOut } = useAuth();

  return (
    <nav className="border-b border-gray-800 bg-gray-900">
      <div className="mx-auto flex max-w-4xl items-center justify-between px-4 py-3">
        <Link href="/" className="text-xl font-bold text-emerald-400">
          OverCast
        </Link>
        <div className="flex items-center gap-6">
          <Link href="/matches" className="text-sm text-gray-300 hover:text-white">
            Matches
          </Link>
          <Link href="/groups" className="text-sm text-gray-300 hover:text-white">
            Groups
          </Link>
          {user && (
            <button
              onClick={signOut}
              className="text-sm text-gray-400 hover:text-red-400"
            >
              Sign Out
            </button>
          )}
        </div>
      </div>
    </nav>
  );
}
