"use client";

import { useQuery } from "@tanstack/react-query";
import { FileDown, Loader2 } from "lucide-react";
import { Badge, KeyValue, SectionLabel, useAction } from "@/components/shared/misc";
import { Button } from "@/components/ui/button";
import { SidePanel } from "@/components/ui/side-panel";
import { api, saveBase64Pdf } from "@/lib/api";
import { formatDate, formatDateTime } from "@/lib/format";
import type { Assessment } from "@/lib/types";
import { VISIT_LABEL, pasiBand, pasiTone } from "@/lib/vocab";

export const PasiBadge = ({ score }: { score: number }) => <Badge tone={pasiTone(score)}>{pasiBand(score)}</Badge>;

/** Full view of one assessment with a PDF button. Used by Assessments and the doctor hub. */
export function AssessmentPanel({ id, cached, onClose }: { id: string; cached?: Assessment; onClose: () => void }) {
  // The list already holds the full record; fetch only when opened from a link.
  const query = useQuery({ queryKey: ["assessments", id], queryFn: () => api.get<Assessment>(`assessments/${id}`), enabled: !cached, initialData: cached });
  const a = query.data;

  const pdf = useAction(() => api.post<{ pdfBase64: string }>("reports/generate", { assessmentId: id }), {
    success: "Report downloaded",
    invalidate: [["reports"], ["assessments"]],
    onSuccess: (r) => saveBase64Pdf(r.pdfBase64, `PAC_Easy_${(a?.patient?.name ?? "assessment").replace(/\s+/g, "_")}_${a?.visitType ?? ""}.pdf`),
  });

  const flagged = a?.comorbiditiesRisks?.flaggedSummary ?? [];

  return (
    <SidePanel
      open
      onOpenChange={(o) => !o && onClose()}
      size="md"
      title={a?.patient?.name ?? "Assessment"}
      subtitle={a ? `${VISIT_LABEL[a.visitType] ?? a.visitType} · ${formatDateTime(a.createdAt)}` : undefined}
      status={a ? <PasiBadge score={a.pasiScore} /> : null}
      headerActions={
        <Button variant="outline" size="sm" disabled={!a || pdf.isPending} onClick={() => pdf.mutate(undefined)}>
          {pdf.isPending ? <Loader2 className="animate-spin" /> : <FileDown />} PDF
        </Button>
      }
    >
      {query.error ? (
        <p className="text-table text-danger">{query.error.message}</p>
      ) : !a ? (
        <p className="text-table text-muted-foreground">Loading…</p>
      ) : (
        <>
          <dl className="grid grid-cols-2 overflow-hidden rounded-xl border border-border sm:grid-cols-4">
            {[
              ["PASI", a.pasiScore.toFixed(1)],
              ["BSA", `${a.bsaTotal.toFixed(1)}%`],
              ["NAPSI", String(a.napsiTotal)],
              ["DLQI", a.dlqiScore === null ? "—" : `${a.dlqiScore}/30`],
            ].map(([label, value]) => (
              <div key={label} className="flex flex-col gap-0.5 px-4 py-3 shadow-[inset_-1px_-1px_0_var(--border-subtle)]">
                <dt className="text-xs text-muted-foreground">{label}</dt>
                <dd className="text-lg font-semibold text-strong tabular-nums">{value}</dd>
              </div>
            ))}
          </dl>
          <KeyValue
            items={[
              { label: "Doctor", value: a.user?.name },
              { label: "Patient phone", value: a.patient?.mobileNumber ?? "—" },
              { label: "PGA", value: a.pgaScore ?? "—" },
              { label: "PASI 50 / 75 / 90", value: [a.pasi50, a.pasi75, a.pasi90].map((x) => (x ? "Yes" : "No")).join(" / "), hidden: a.pasi50 === undefined },
              { label: "Adverse effects", value: a.adverseEffects ?? "None" },
              { label: "Report", value: a.report ? `Generated ${formatDate(a.report.createdAt ?? a.createdAt)}` : "Not generated" },
            ]}
          />
          <div className="flex flex-col gap-2">
            <SectionLabel>Dermoscopic features</SectionLabel>
            <KeyValue
              items={[
                { label: "Vascular", value: a.dermoscopicVascular ?? "—" },
                { label: "Scale", value: a.dermoscopicScale ?? "—" },
                { label: "Background", value: a.dermoscopicBackground ?? "—" },
                { label: "Additional", value: a.dermoscopicAdditional ?? "—" },
              ]}
            />
          </div>
          <div className="flex flex-col gap-2">
            <SectionLabel>Comorbidity flags</SectionLabel>
            {flagged.length === 0 ? (
              <p className="text-table text-muted-foreground">No comorbidity flagged.</p>
            ) : (
              <ul className="flex flex-col gap-1.5">
                {flagged.map((f) => (
                  <li key={f} className="rounded-lg bg-warning-subtle px-3 py-2 text-table text-strong">
                    {f}
                  </li>
                ))}
              </ul>
            )}
          </div>
          {a.notes ? (
            <div className="flex flex-col gap-2">
              <SectionLabel>Notes</SectionLabel>
              <p className="text-table whitespace-pre-line text-body">{a.notes}</p>
            </div>
          ) : null}
        </>
      )}
    </SidePanel>
  );
}
