"use client";

import { CheckCircle2, ClipboardList, Stethoscope, UserPlus, UsersRound } from "lucide-react";
import { useRouter, useSearchParams } from "next/navigation";
import { Suspense, useMemo, useState } from "react";
import { PasiBadge } from "@/components/features/assessment-panel";
import { AddPatientPanel, PatientPanel, ageInYears } from "@/components/features/patient-panel";
import { ListCard, MobileRow, TwoLine, type Column } from "@/components/shared/list-card";
import { Badge } from "@/components/shared/misc";
import { Button } from "@/components/ui/button";
import { PageHeader } from "@/components/ui/page-header";
import { StatCards } from "@/components/ui/stat-cards";
import { StatusTabs } from "@/components/ui/status-tabs";
import { formatDate, formatNumber } from "@/lib/format";
import { usePatients } from "@/lib/queries";
import type { PatientWithDetails } from "@/lib/types";
import { GENDER_LABEL } from "@/lib/vocab";

type Tab = "all" | "plaque" | "scalp_nail" | "completed" | "other";
const PAGE_SIZE = 25;

export default function PatientsPage() {
  return (
    <Suspense>
      <PatientsScreen />
    </Suspense>
  );
}

function PatientsScreen() {
  const params = useSearchParams();
  const router = useRouter();
  const [tab, setTab] = useState<Tab>("all");
  const [search, setSearch] = useState(params.get("search") ?? "");
  const [page, setPage] = useState(1);
  const [openId, setOpenId] = useState<string | null>(params.get("open"));
  const [registering, setRegistering] = useState(params.get("new") === "1");

  const query = usePatients();
  const all = query.data;

  const isCompleted16 = (p: PatientWithDetails) =>
    p.assessments?.some((a) => a.visitType === "WEEK_16");

  const matchTab = (p: PatientWithDetails, t: Tab) => {
    if (t === "all") return true;
    if (t === "completed") return isCompleted16(p);
    const cat = (p.category ?? "").toLowerCase();
    if (t === "plaque") return cat.includes("plaque") || cat.includes("chronic");
    if (t === "scalp_nail") return cat.includes("scalp") || cat.includes("nail");
    if (t === "other") return !cat.includes("plaque") && !cat.includes("scalp") && !cat.includes("nail");
    return true;
  };

  const filtered = useMemo(() => {
    if (!all) return undefined;
    const q = search.trim().toLowerCase();
    return all.filter(
      (p) =>
        matchTab(p, tab) &&
        (!q ||
          [
            p.name,
            p.mobileNumber,
            p.category,
            p.subcategory,
            p.user?.name,
            p.user?.hospital,
            p.firstTreatment,
            p.secondTreatment,
            p.notes,
          ].some((v) => (v ?? "").toLowerCase().includes(q))),
    );
  }, [all, tab, search]);

  const totalPages = filtered ? Math.max(1, Math.ceil(filtered.length / PAGE_SIZE)) : 1;
  const safePage = Math.min(page, totalPages);
  const count = (t: Tab) => all?.filter((p) => matchTab(p, t)).length;
  const totalVisits = all?.reduce((sum, p) => sum + (p.assessments?.length ?? 0), 0) ?? 0;
  const completedCount = all?.filter(isCompleted16).length ?? 0;

  const closeRegister = () => {
    setRegistering(false);
    if (params.get("new")) router.replace("/patients/");
  };

  const openPatient = useMemo(() => {
    if (!openId || !all) return null;
    return all.find((p) => p.id === openId) ?? null;
  }, [openId, all]);

  const columns: Column<PatientWithDetails>[] = [
    {
      key: "name",
      header: "Patient",
      cell: (p) => {
        const age = ageInYears(p.dateOfBirth);
        const sub = [p.gender ? GENDER_LABEL[p.gender] : null, age !== null ? `${age} yrs` : null]
          .filter(Boolean)
          .join(" · ");
        return <TwoLine primary={p.name} secondary={sub || p.mobileNumber || undefined} />;
      },
    },
    {
      key: "doctor",
      header: "Attending doctor",
      cell: (p) => (
        <TwoLine
          primary={p.user?.name ?? "—"}
          secondary={p.user?.hospital ?? undefined}
        />
      ),
      className: "max-lg:hidden",
    },
    {
      key: "category",
      header: "Clinical category",
      cell: (p) => (
        <TwoLine
          primary={p.category ?? "General"}
          secondary={p.subcategory ?? undefined}
        />
      ),
      className: "max-md:hidden",
    },
    {
      key: "latest_pasi",
      header: "Latest PASI",
      align: "right",
      cell: (p) => {
        const latest = p.assessments?.[0];
        if (!latest) return <span className="text-muted-foreground">—</span>;
        return (
          <div className="flex items-center justify-end gap-1.5">
            <span className="font-semibold text-strong tabular-nums">{latest.pasiScore.toFixed(1)}</span>
            <PasiBadge score={latest.pasiScore} />
          </div>
        );
      },
    },
    {
      key: "visits",
      header: "Visits",
      align: "right",
      cell: (p) => formatNumber(p.assessments?.length ?? 0),
    },
    {
      key: "treatment",
      header: "First treatment",
      cell: (p) => (
        <span className="block max-w-56 truncate text-xs text-muted-foreground">
          {p.firstTreatment ?? "—"}
        </span>
      ),
      className: "max-xl:hidden",
    },
    {
      key: "registered",
      header: "Registered",
      cell: (p) => (
        <span className="text-xs text-muted-foreground tabular-nums">
          {formatDate(p.createdAt)}
        </span>
      ),
      className: "max-md:hidden",
    },
  ];

  return (
    <>
      <PageHeader
        title="Patients"
        description="Registered clinical patients, treatment timelines, longitudinal visits, and attending doctors."
        actions={
          <Button onClick={() => setRegistering(true)}>
            <UserPlus /> Register patient
          </Button>
        }
      />

      <StatCards
        items={[
          {
            id: "total",
            label: "Total patients",
            value: all ? formatNumber(all.length) : null,
            icon: UsersRound,
            onClick: () => setTab("all"),
            active: tab === "all",
          },
          {
            id: "visits",
            label: "Recorded visits",
            value: all ? formatNumber(totalVisits) : null,
            icon: ClipboardList,
            tone: "muted",
          },
          {
            id: "completed",
            label: "16-Week protocol completed",
            value: all ? formatNumber(completedCount) : null,
            icon: CheckCircle2,
            tone: "success",
            onClick: () => setTab("completed"),
            active: tab === "completed",
          },
          {
            id: "doctors",
            label: "Attending doctors",
            value: all ? formatNumber(new Set(all.map((p) => p.userId).filter(Boolean)).size) : null,
            icon: Stethoscope,
            tone: "muted",
          },
        ]}
      />

      <ListCard<PatientWithDetails>
        tabs={
          <StatusTabs<Tab>
            value={tab}
            onValueChange={(v) => {
              setTab(v);
              setPage(1);
            }}
            items={[
              { value: "all", label: "All patients", count: all?.length },
              { value: "plaque", label: "Plaque", count: count("plaque") },
              { value: "scalp_nail", label: "Scalp & Nail", count: count("scalp_nail") },
              { value: "completed", label: "16-Wk Done", count: count("completed") },
              { value: "other", label: "Other", count: count("other") },
            ]}
          />
        }
        search={search}
        onSearch={(v) => {
          setSearch(v);
          setPage(1);
        }}
        searchPlaceholder="Search by name, phone, category or doctor"
        onRefresh={() => void query.refetch()}
        refreshing={query.isFetching}
        loading={query.isLoading}
        columns={columns}
        rows={filtered?.slice((safePage - 1) * PAGE_SIZE, safePage * PAGE_SIZE)}
        rowKey={(p) => p.id}
        onRowClick={(p) => setOpenId(p.id)}
        page={safePage}
        totalPages={totalPages}
        total={filtered?.length}
        onPage={setPage}
        error={query.error}
        onRetry={() => void query.refetch()}
        mobile={(p) => {
          const latest = p.assessments?.[0];
          return (
            <MobileRow
              title={p.name}
              trailing={
                latest ? (
                  <span className="flex items-center gap-1.5 font-semibold text-strong">
                    PASI {latest.pasiScore.toFixed(1)}
                    <PasiBadge score={latest.pasiScore} />
                  </span>
                ) : (
                  <span>{p.assessments?.length ?? 0} visits</span>
                )
              }
              meta={[p.user?.name, p.category ?? "General"].filter(Boolean).join(" · ")}
              badges={p.gender ? <Badge tone="neutral">{p.gender}</Badge> : null}
            />
          );
        }}
      />

      {openId ? (
        <PatientPanel
          id={openId}
          patient={openPatient}
          onClose={() => {
            setOpenId(null);
            if (params.get("open")) router.replace("/patients/");
          }}
        />
      ) : null}

      {registering ? (
        <AddPatientPanel
          onClose={closeRegister}
          onCreated={(newId) => setOpenId(newId)}
        />
      ) : null}
    </>
  );
}
