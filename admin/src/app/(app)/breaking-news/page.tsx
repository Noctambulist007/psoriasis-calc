"use client";

import { Newspaper, PauseCircle, PlayCircle } from "lucide-react";
import { MasterScreen, type FieldSpec } from "@/components/features/master-screen";
import { MobileRow, TwoLine, type Column } from "@/components/shared/list-card";
import { ActiveBadge, Badge } from "@/components/shared/misc";
import { formatDate } from "@/lib/format";
import type { BreakingNews } from "@/lib/types";
import { NEWS_BADGES, NEWS_BADGE_LABEL, NEWS_BADGE_TONE } from "@/lib/vocab";

const badge = (n: BreakingNews) => (n.badge ? <Badge tone={NEWS_BADGE_TONE[n.badge] ?? "neutral"}>{NEWS_BADGE_LABEL[n.badge] ?? n.badge}</Badge> : null);

const columns: Column<BreakingNews>[] = [
  { key: "title", header: "Headline", cell: (n) => <TwoLine primary={n.title} secondary={n.content} className="max-w-xl" /> },
  { key: "badge", header: "Badge", cell: badge },
  { key: "priority", header: "Priority", align: "right", cell: (n) => n.priority },
  { key: "created", header: "Added", cell: (n) => formatDate(n.createdAt), className: "max-xl:hidden" },
  { key: "status", header: "Status", cell: (n) => <ActiveBadge active={n.isActive} /> },
];

const fields: FieldSpec[] = [
  { key: "title", label: "Headline", type: "text", required: true, wide: true },
  { key: "content", label: "Details", type: "textarea" },
  { key: "linkUrl", label: "Link", type: "url", placeholder: "https://…" },
  { key: "badge", label: "Badge", type: "select", options: NEWS_BADGES },
  { key: "priority", label: "Priority", type: "number", hint: "Higher shows first." },
  { key: "isActive", label: "Active", type: "switch", description: "Inactive items are hidden from the app ticker." },
];

export default function BreakingNewsPage() {
  return (
    <MasterScreen<BreakingNews>
      title="Breaking news"
      description="Short announcements in the mobile app's news ticker, highest priority first."
      noun="news item"
      endpoint="breaking-news"
      columns={columns}
      mobile={(n) => <MobileRow title={n.title} trailing={`P${n.priority}`} meta={n.content ?? undefined} badges={<>{badge(n)}{n.isActive ? null : <ActiveBadge active={false} />}</>} />}
      fields={fields}
      searchKeys={["title", "content", "badge"]}
      searchPlaceholder="Headline or text"
      panelTitle={(n) => n.title}
      stats={(rows) => [
        { id: "all", label: "News items", value: rows.length, icon: Newspaper },
        { id: "on", label: "Active", value: rows.filter((n) => n.isActive).length, icon: PlayCircle, tone: "success" },
        { id: "off", label: "Inactive", value: rows.filter((n) => !n.isActive).length, icon: PauseCircle, tone: "muted" },
      ]}
    />
  );
}
