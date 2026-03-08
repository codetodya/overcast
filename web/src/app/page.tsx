"use client";

import dynamic from "next/dynamic";

const Home = dynamic(() => import("@/components/pages/home"), { ssr: false });

export default function Page() {
  return <Home />;
}
