"use client";

import dynamic from "next/dynamic";

const Matches = dynamic(() => import("@/components/pages/matches"), { ssr: false });

export default function Page() {
  return <Matches />;
}
