"use client";

import { Megaphone, PauseCircle, PlayCircle } from "lucide-react";
import { MasterScreen, Thumb, type FieldSpec } from "@/components/features/master-screen";
import { MobileRow, TwoLine, type Column } from "@/components/shared/list-card";
import { ActiveBadge } from "@/components/shared/misc";
import type { Promo } from "@/lib/types";
import { PROMO_POSITIONS, PROMO_POSITION_LABEL } from "@/lib/vocab";

const columns: Column<Promo>[] = [
  {
    key: "banner",
    header: "Banner",
    cell: (p) => (
      <div className="flex min-w-0 items-center gap-3">
        <Thumb src={p.imageUrl} className="w-16" />
        <TwoLine primary={p.title} secondary={p.subtitle} />
      </div>
    ),
  },
  { key: "position", header: "Position", cell: (p) => PROMO_POSITION_LABEL[p.position] ?? p.position },
  { key: "order", header: "Order", align: "right", cell: (p) => p.order },
  { key: "link", header: "Link", cell: (p) => (p.linkUrl ? <span className="block max-w-56 truncate text-link">{p.linkUrl}</span> : <span className="text-subtle">—</span>), className: "max-xl:hidden" },
  { key: "status", header: "Status", cell: (p) => <ActiveBadge active={p.isActive} /> },
];

const fields: FieldSpec[] = [
  { key: "title", label: "Title", type: "text", required: true, wide: true },
  { key: "subtitle", label: "Subtitle", type: "textarea" },
  { key: "imageUrl", label: "Banner image", type: "image", upload: "promo/upload", required: true },
  { key: "linkUrl", label: "Link", type: "url", placeholder: "https://…", hint: "Opened when the banner is tapped." },
  { key: "position", label: "Position", type: "select", options: PROMO_POSITIONS },
  { key: "order", label: "Display order", type: "number" },
  { key: "isActive", label: "Active", type: "switch", description: "Inactive banners are hidden from the app." },
];

export default function PromoPage() {
  return (
    <MasterScreen<Promo>
      title="Promo banners"
      description="Banners and pop-ups shown on the mobile app's home screen."
      noun="banner"
      endpoint="promo"
      columns={columns}
      mobile={(p) => (
        <div className="flex items-center gap-3">
          <Thumb src={p.imageUrl} className="w-14" />
          <div className="flex min-w-0 flex-1 flex-col gap-1">
            <MobileRow title={p.title} meta={`${PROMO_POSITION_LABEL[p.position] ?? p.position} · order ${p.order}`} badges={p.isActive ? null : <ActiveBadge active={false} />} />
          </div>
        </div>
      )}
      fields={fields}
      searchKeys={["title", "subtitle", "position"]}
      searchPlaceholder="Title or position"
      stats={(rows) => [
        { id: "all", label: "Banners", value: rows.length, icon: Megaphone },
        { id: "on", label: "Active", value: rows.filter((p) => p.isActive).length, icon: PlayCircle, tone: "success" },
        { id: "off", label: "Inactive", value: rows.filter((p) => !p.isActive).length, icon: PauseCircle, tone: "muted" },
      ]}
    />
  );
}
