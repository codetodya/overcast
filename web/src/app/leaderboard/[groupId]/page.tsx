"use client";

import dynamic from "next/dynamic";

const Leaderboard = dynamic(() => import("@/components/pages/leaderboard"), { ssr: false });

export default function Page() {
  return <Leaderboard />;
}
