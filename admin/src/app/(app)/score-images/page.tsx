"use client";

import { MasterScreen, Thumb, type FieldSpec } from "@/components/features/master-screen";
import { MobileRow, TwoLine, type Column } from "@/components/shared/list-card";
import type { ScoreImage } from "@/lib/types";
import { SCORE_IMAGE_CATEGORIES, SCORE_IMAGE_CATEGORY_LABEL } from "@/lib/vocab";

const columns: Column<ScoreImage>[] = [
  {
    key: "image",
    header: "Image",
    cell: (i) => (
      <div className="flex min-w-0 items-center gap-3">
        <Thumb src={i.imageUrl} />
        <TwoLine primary={i.title} secondary={i.description} className="max-w-md" />
      </div>
    ),
  },
  { key: "category", header: "Category", cell: (i) => SCORE_IMAGE_CATEGORY_LABEL[i.category] ?? i.category },
  { key: "score", header: "Grade", align: "right", cell: (i) => i.score },
];

const fields: FieldSpec[] = [
  { key: "title", label: "Title", type: "text", required: true, wide: true },
  { key: "category", label: "Category", type: "select", required: true, options: SCORE_IMAGE_CATEGORIES },
  { key: "score", label: "Grade", type: "number", required: true, hint: "Severity 0–4, or finger number 1–5." },
  { key: "imageUrl", label: "Image", type: "image", upload: "score-images/upload", required: true },
  { key: "description", label: "Description", type: "textarea" },
];

export default function ScoreImagesPage() {
  return (
    <MasterScreen<ScoreImage>
      title="Scoring images"
      description="Reference photos doctors compare against when grading PASI and NAPSI in the app."
      noun="image"
      endpoint="score-images"
      columns={columns}
      mobile={(i) => (
        <div className="flex items-center gap-3">
          <Thumb src={i.imageUrl} className="size-12" />
          <div className="flex min-w-0 flex-1 flex-col gap-1">
            <MobileRow title={i.title} trailing={`Grade ${i.score}`} meta={SCORE_IMAGE_CATEGORY_LABEL[i.category] ?? i.category} />
          </div>
        </div>
      )}
      fields={fields}
      searchKeys={["title", "description", "category"]}
      searchPlaceholder="Title or description"
      tabs={[{ value: "all", label: "All" }, ...SCORE_IMAGE_CATEGORIES.map((c) => ({ value: c.value, label: c.label, match: (i: ScoreImage) => i.category === c.value }))]}
    />
  );
}
