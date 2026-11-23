"use client";

import { BookOpen, Eye, EyeOff } from "lucide-react";
import { MasterScreen, type FieldSpec } from "@/components/features/master-screen";
import { MobileRow, TwoLine, type Column } from "@/components/shared/list-card";
import { Badge, SectionLabel } from "@/components/shared/misc";
import { formatDate } from "@/lib/format";
import type { Content } from "@/lib/types";
import { CONTENT_CATEGORIES, CONTENT_CATEGORY_LABEL } from "@/lib/vocab";

const columns: Column<Content>[] = [
  { key: "title", header: "Guide", cell: (c) => <TwoLine primary={c.title} secondary={`/${c.slug}`} /> },
  { key: "category", header: "Category", cell: (c) => CONTENT_CATEGORY_LABEL[c.category] ?? c.category, className: "max-lg:hidden" },
  { key: "order", header: "Order", align: "right", cell: (c) => c.order },
  { key: "updated", header: "Updated", cell: (c) => formatDate(c.updatedAt), className: "max-xl:hidden" },
  { key: "status", header: "Status", cell: (c) => <Badge tone={c.isPublished ? "success" : "neutral"}>{c.isPublished ? "Published" : "Draft"}</Badge> },
];

const fields: FieldSpec[] = [
  { key: "title", label: "Title", type: "text", required: true, wide: true },
  { key: "slug", label: "Slug", type: "text", required: true, hint: "Used by the app to open the guide, e.g. pasi." },
  { key: "category", label: "Category", type: "select", required: true, options: CONTENT_CATEGORIES },
  { key: "order", label: "Display order", type: "number", hint: "Lower numbers show first." },
  { key: "htmlContent", label: "HTML content", type: "textarea", required: true, hint: "Rendered as-is inside the mobile app." },
  { key: "isPublished", label: "Published", type: "switch", description: "Draft guides are hidden from the app." },
];

export default function ContentPage() {
  return (
    <MasterScreen<Content>
      title="Guides"
      description="Medical guides and calculator tutorials shown inside the mobile app."
      noun="guide"
      endpoint="content"
      columns={columns}
      mobile={(c) => (
        <MobileRow
          title={c.title}
          meta={`${CONTENT_CATEGORY_LABEL[c.category] ?? c.category} · /${c.slug}`}
          badges={c.isPublished ? null : <Badge tone="neutral">Draft</Badge>}
        />
      )}
      fields={fields}
      searchKeys={["title", "slug", "category"]}
      searchPlaceholder="Title or slug"
      tabs={[
        { value: "all", label: "All" },
        { value: "published", label: "Published", match: (c) => c.isPublished },
        { value: "draft", label: "Drafts", match: (c) => !c.isPublished },
      ]}
      stats={(rows) => [
        { id: "all", label: "Guides", value: rows.length, icon: BookOpen },
        { id: "pub", label: "Published", value: rows.filter((c) => c.isPublished).length, icon: Eye, tone: "success" },
        { id: "draft", label: "Drafts", value: rows.filter((c) => !c.isPublished).length, icon: EyeOff, tone: "muted" },
      ]}
      extraPanel={(c) => (
        <div className="flex flex-col gap-2">
          <SectionLabel>Saved version preview</SectionLabel>
          {/* Sandboxed: guide HTML can't run scripts or reach the admin session. */}
          <iframe title={`Preview of ${c.title}`} sandbox="" srcDoc={c.htmlContent} className="h-96 w-full rounded-lg border border-border bg-white" />
        </div>
      )}
    />
  );
}
