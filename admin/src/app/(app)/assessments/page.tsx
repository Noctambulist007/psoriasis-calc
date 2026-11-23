"use client";

import { useQuery } from "@tanstack/react-query";
import { useSearchParams } from "next/navigation";
import { Suspense, useMemo, useState } from "react";
import { ListCard, MobileRow, TwoLine, type Column } from "@/components/shared/list-card";
import { AssessmentPanel, PasiBadge } from "@/components/features/assessment-panel";
import { PageHeader } from "@/components/ui/page-header";
import { StatusTabs } from "@/components/ui/status-tabs";
import { api } from "@/lib/api";
import { formatDate } from "@/lib/format";
import type { Assessment } from "@/lib/types";
import { VISIT_LABEL, pasiBand } from "@/lib/vocab";

type Tab = "all" | "baseline" | "followup" | "mild" | "moderate" | "severe";
const PAGE_SIZE = 25;

export default function AssessmentsPage() {
  return (
    <Suspense>
      <AssessmentsScreen />
    </Suspense>
  );
}

function AssessmentsScreen() {
  const params = useSearchParams();
  const [tab, setTab] = useState<Tab>("all");
  const [search, setSearch] = useState("");
  const [page, setPage] = useState(1);
  const [openId, setOpenId] = useState<string | null>(params.get("open"));

  const query = useQuery({ queryKey: ["assessments"], queryFn: () => api.get<Assessment[]>("assessments") });
  const all = query.data;

  const filtered = useMemo(() => {
    if (!all) return undefined;
    const q = search.trim().toLowerCase();
    return all.filter((a) => {
      const band = pasiBand(a.pasiScore).toLowerCase();
      const okTab =
        tab === "all" ||
        (tab === "baseline" && a.visitType === "BASELINE") ||
        (tab === "followup" && a.visitType !== "BASELINE") ||
        tab === band;
      return okTab && (!q || [a.patient?.name, a.patient?.mobileNumber, a.user?.name].some((v) => (v ?? "").toLowerCase().includes(q)));
    });
  }, [all, tab, search]);
  const totalPages = filtered ? Math.max(1, Math.ceil(filtered.length / PAGE_SIZE)) : 1;
  const safePage = Math.min(page, totalPages);
  const count = (t: Tab) =>
    all?.filter((a) => (t === "baseline" ? a.visitType === "BASELINE" : t === "followup" ? a.visitType !== "BASELINE" : pasiBand(a.pasiScore).toLowerCase() === t)).length;

  const columns: Column<Assessment>[] = [
    { key: "patient", header: "Patient", cell: (a) => <TwoLine primary={a.patient?.name ?? "—"} secondary={a.patient?.mobileNumber ?? undefined} /> },
    { key: "doctor", header: "Doctor", cell: (a) => a.user?.name ?? "—", className: "max-lg:hidden" },
    { key: "visit", header: "Visit", cell: (a) => VISIT_LABEL[a.visitType] ?? a.visitType },
    { key: "pasi", header: "PASI", align: "right", cell: (a) => <span className="font-medium text-strong">{a.pasiScore.toFixed(1)}</span> },
    { key: "bsa", header: "BSA %", align: "right", cell: (a) => a.bsaTotal.toFixed(1), className: "max-md:hidden" },
    { key: "napsi", header: "NAPSI", align: "right", cell: (a) => a.napsiTotal, className: "max-xl:hidden" },
    { key: "severity", header: "Severity", cell: (a) => <PasiBadge score={a.pasiScore} /> },
    { key: "date", header: "Date", cell: (a) => formatDate(a.createdAt), className: "max-xl:hidden" },
  ];

  return (
    <>
      <PageHeader title="Assessments" description="Every PASI, BSA, NAPSI and DLQI assessment recorded by doctors and the public calculator." />
      <ListCard
        tabs={
          <StatusTabs<Tab>
            value={tab}
            onValueChange={(v) => {
              setTab(v);
              setPage(1);
            }}
            items={[
              { value: "all", label: "All", count: all?.length },
              { value: "baseline", label: "Baseline", count: count("baseline") },
              { value: "followup", label: "Follow-up", count: count("followup") },
              { value: "mild", label: "Mild", count: count("mild") },
              { value: "moderate", label: "Moderate", count: count("moderate") },
              { value: "severe", label: "Severe", count: count("severe") },
            ]}
          />
        }
        search={search}
        onSearch={(v) => {
          setSearch(v);
          setPage(1);
        }}
        searchPlaceholder="Patient, phone or doctor"
        onRefresh={() => void query.refetch()}
        refreshing={query.isFetching}
        columns={columns}
        rows={filtered?.slice((safePage - 1) * PAGE_SIZE, safePage * PAGE_SIZE)}
        rowKey={(a) => a.id}
        onRowClick={(a) => setOpenId(a.id)}
        mobile={(a) => (
          <MobileRow
            title={a.patient?.name ?? "Patient"}
            trailing={`PASI ${a.pasiScore.toFixed(1)}`}
            meta={`${a.user?.name ?? "—"} · ${VISIT_LABEL[a.visitType] ?? a.visitType} · ${formatDate(a.createdAt)}`}
            badges={<PasiBadge score={a.pasiScore} />}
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
      {openId ? <AssessmentPanel id={openId} cached={all?.find((a) => a.id === openId)} onClose={() => setOpenId(null)} /> : null}
    </>
  );
}
