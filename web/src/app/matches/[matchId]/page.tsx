"use client";

import dynamic from "next/dynamic";

const MatchDetail = dynamic(() => import("@/components/pages/match-detail"), { ssr: false });

export default function Page() {
  return <MatchDetail />;
}
