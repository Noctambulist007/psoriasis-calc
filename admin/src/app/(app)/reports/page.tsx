"use client";

import { useQuery } from "@tanstack/react-query";
import { FileDown, Loader2 } from "lucide-react";
import { useMemo, useState } from "react";
import { ListCard, MobileRow, TwoLine, type Column } from "@/components/shared/list-card";
import { Badge } from "@/components/shared/misc";
import { Button } from "@/components/ui/button";
import { PageHeader } from "@/components/ui/page-header";
import { toast } from "@/components/ui/sonner";
import { api, downloadPdf } from "@/lib/api";
import { formatDateTime } from "@/lib/format";
import type { Report } from "@/lib/types";
import { VISIT_LABEL, pasiBand, pasiTone } from "@/lib/vocab";

const PAGE_SIZE = 25;

export default function ReportsPage() {
  const [search, setSearch] = useState("");
  const [page, setPage] = useState(1);
  const [downloading, setDownloading] = useState<string | null>(null);

  const query = useQuery({ queryKey: ["reports"], queryFn: () => api.get<Report[]>("reports") });
  const all = query.data;

  const filtered = useMemo(() => {
    if (!all) return undefined;
    const q = search.trim().toLowerCase();
    return q ? all.filter((r) => [r.patient?.name, r.user?.name, r.id].some((v) => (v ?? "").toLowerCase().includes(q))) : all;
  }, [all, search]);
  const totalPages = filtered ? Math.max(1, Math.ceil(filtered.length / PAGE_SIZE)) : 1;
  const safePage = Math.min(page, totalPages);

  const download = async (r: Report) => {
    setDownloading(r.id);
    try {
      await downloadPdf(`reports/${r.id}/download`, `PAC_Easy_Report_${(r.patient?.name ?? r.id).replace(/\s+/g, "_")}.pdf`);
    } catch (err) {
      toast.error((err as Error).message);
    } finally {
      setDownloading(null);
    }
  };

  const action = (r: Report) => (
    <Button
      variant="outline"
      size="sm"
      disabled={downloading === r.id}
      onClick={(e) => {
        e.stopPropagation();
        void download(r);
      }}
    >
      {downloading === r.id ? <Loader2 className="animate-spin" /> : <FileDown />} PDF
    </Button>
  );

  const columns: Column<Report>[] = [
    { key: "patient", header: "Patient", cell: (r) => <TwoLine primary={r.patient?.name ?? "—"} secondary={`#${r.id.slice(0, 8)}`} /> },
    { key: "doctor", header: "Doctor", cell: (r) => r.user?.name ?? "—", className: "max-lg:hidden" },
    { key: "visit", header: "Visit", cell: (r) => (r.assessment ? (VISIT_LABEL[r.assessment.visitType] ?? r.assessment.visitType) : "—") },
    {
      key: "pasi",
      header: "PASI",
      cell: (r) =>
        r.assessment ? (
          <span className="flex items-center gap-2">
            <span className="font-medium text-strong tabular-nums">{r.assessment.pasiScore.toFixed(1)}</span>
            <Badge tone={pasiTone(r.assessment.pasiScore)}>{pasiBand(r.assessment.pasiScore)}</Badge>
          </span>
        ) : (
          "—"
        ),
    },
    { key: "created", header: "Created", cell: (r) => formatDateTime(r.createdAt), className: "max-xl:hidden" },
    { key: "action", header: <span className="sr-only">Download</span>, align: "right", cell: action },
  ];

  return (
    <>
      <PageHeader title="Reports" description="Clinical PDF reports. Each one is rendered fresh from its assessment when downloaded." />
      <ListCard
        search={search}
        onSearch={(v) => {
          setSearch(v);
          setPage(1);
        }}
        searchPlaceholder="Patient, doctor or report ID"
        onRefresh={() => void query.refetch()}
        refreshing={query.isFetching}
        columns={columns}
        rows={filtered?.slice((safePage - 1) * PAGE_SIZE, safePage * PAGE_SIZE)}
        rowKey={(r) => r.id}
        onRowClick={(r) => void download(r)}
        mobile={(r) => (
          <MobileRow
            title={r.patient?.name ?? "Patient"}
            trailing={downloading === r.id ? <Loader2 className="size-4 animate-spin" /> : <FileDown className="size-4" />}
            meta={`${r.user?.name ?? "—"} · ${formatDateTime(r.createdAt)}`}
            badges={r.assessment ? <Badge tone={pasiTone(r.assessment.pasiScore)}>{`PASI ${r.assessment.pasiScore.toFixed(1)}`}</Badge> : null}
          />
        )}
        loading={query.isLoading}
        error={query.error}
        onRetry={() => void query.refetch()}
        page={safePage}
        totalPages={totalPages}
        total={filtered?.length}
        onPage={setPage}
      />
    </>
  );
}
