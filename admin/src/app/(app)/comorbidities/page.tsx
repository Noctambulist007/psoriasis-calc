"use client";

import { MasterScreen, defaultPayload, type FieldSpec } from "@/components/features/master-screen";
import { MobileRow, TwoLine, type Column } from "@/components/shared/list-card";
import { Badge } from "@/components/shared/misc";
import type { Comorbidity } from "@/lib/types";
import { COMORBIDITY_CATEGORIES, COMORBIDITY_CATEGORY_LABEL, CRITERION_TYPES, CRITERION_TYPE_LABEL, RISK_LEVELS, RISK_TONE } from "@/lib/vocab";

const columns: Column<Comorbidity>[] = [
  { key: "title", header: "Criterion", cell: (c) => <TwoLine primary={c.title} secondary={c.code} className="max-w-md" /> },
  { key: "category", header: "Category", cell: (c) => COMORBIDITY_CATEGORY_LABEL[c.category] ?? c.category, className: "max-lg:hidden" },
  { key: "type", header: "Input", cell: (c) => CRITERION_TYPE_LABEL[c.type] ?? c.type },
  { key: "options", header: "Options", cell: (c) => (c.options?.length ? <span className="block max-w-64 truncate">{c.options.join(" · ")}</span> : <span className="text-subtle">—</span>), className: "max-xl:hidden" },
  { key: "risk", header: "Risk", cell: (c) => (c.riskLevel ? <Badge tone={RISK_TONE[c.riskLevel] ?? "neutral"}>{c.riskLevel.toLowerCase()}</Badge> : <span className="text-subtle">—</span>) },
];

const fields: FieldSpec[] = [
  { key: "title", label: "Title", type: "text", required: true, wide: true },
  { key: "code", label: "Code", type: "text", required: true, hint: "Unique key, e.g. BP_SYSTOLIC." },
  { key: "category", label: "Category", type: "select", required: true, options: COMORBIDITY_CATEGORIES },
  { key: "type", label: "Input type", type: "select", required: true, options: CRITERION_TYPES },
  { key: "riskLevel", label: "Risk level", type: "select", options: RISK_LEVELS },
  { key: "order", label: "Display order", type: "number" },
  { key: "options", label: "Options", type: "textarea", hint: "For select inputs: one option per line." },
  { key: "helpText", label: "Help text", type: "textarea" },
  { key: "description", label: "Description", type: "textarea" },
];

export default function ComorbiditiesPage() {
  return (
    <MasterScreen<Comorbidity>
      title="Comorbidity criteria"
      description="The screening questions in the app's comorbidity decision tree, by category."
      noun="criterion"
      endpoint="comorbidities"
      columns={columns}
      mobile={(c) => <MobileRow title={c.title} meta={`${c.code} · ${CRITERION_TYPE_LABEL[c.type] ?? c.type}`} badges={c.riskLevel ? <Badge tone={RISK_TONE[c.riskLevel] ?? "neutral"}>{c.riskLevel.toLowerCase()}</Badge> : null} />}
      fields={fields}
      searchKeys={["title", "code", "helpText"]}
      searchPlaceholder="Title or code"
      tabs={[{ value: "all", label: "All" }, ...COMORBIDITY_CATEGORIES.map((c) => ({ value: c.value, label: c.label, match: (r: Comorbidity) => r.category === c.value }))]}
      fromRow={(c) => ({ options: (c.options ?? []).join("\n") })}
      toPayload={(values, creating) => {
        const out = defaultPayload(fields, values, creating);
        const options = String(values.options ?? "")
          .split(/\n|,/)
          .map((o) => o.trim())
          .filter(Boolean);
        out.options = options;
        return out;
      }}
    />
  );
}
