"use client";

import dynamic from "next/dynamic";

const JoinGroup = dynamic(() => import("@/components/pages/join-group"), { ssr: false });

export default function Page() {
  return <JoinGroup />;
}
