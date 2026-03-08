"use client";

import dynamic from "next/dynamic";

const GroupDetail = dynamic(() => import("@/components/pages/group-detail"), { ssr: false });

export default function Page() {
  return <GroupDetail />;
}
