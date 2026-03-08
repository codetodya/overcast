"use client";

import dynamic from "next/dynamic";

const Groups = dynamic(() => import("@/components/pages/groups"), { ssr: false });

export default function Page() {
  return <Groups />;
}
