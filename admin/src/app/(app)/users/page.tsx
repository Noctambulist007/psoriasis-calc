"use client";

import { ShieldCheck, Stethoscope, UserPlus, UserX, UsersRound } from "lucide-react";
import { useRouter, useSearchParams } from "next/navigation";
import { Suspense, useMemo, useState } from "react";
import { DoctorPanel, RegisterDoctorPanel } from "@/components/features/doctor-panels";
import { ListCard, MobileRow, TwoLine, type Column } from "@/components/shared/list-card";
import { ActiveBadge } from "@/components/shared/misc";
import { Button } from "@/components/ui/button";
import { PageHeader } from "@/components/ui/page-header";
import { StatCards } from "@/components/ui/stat-cards";
import { StatusTabs } from "@/components/ui/status-tabs";
import { formatNumber } from "@/lib/format";
import { useDashboard } from "@/lib/queries";
import type { User } from "@/lib/types";

type Tab = "all" | "active" | "inactive";
const PAGE_SIZE = 25;

export default function DoctorsPage() {
  return (
    <Suspense>
      <DoctorsScreen />
    </Suspense>
  );
}

function DoctorsScreen() {
  const params = useSearchParams();
  const router = useRouter();
  const [tab, setTab] = useState<Tab>("all");
  const [search, setSearch] = useState(params.get("search") ?? "");
  const [page, setPage] = useState(1);
  const [openId, setOpenId] = useState<string | null>(params.get("open"));
  const [registering, setRegistering] = useState(params.get("new") === "1");

  // Same cache entry as the dashboard: no extra request when coming from there.
  const query = useDashboard();
  const all = query.data?.usersList;

  // Doctors module shows only doctors
  const doctorsList = useMemo(() => all?.filter((u) => u.role === "DOCTOR"), [all]);
  const doctorsCount = doctorsList?.length;
  const activeCount = doctorsList?.filter((u) => u.isActive).length;
  const inactiveCount = doctorsList?.filter((u) => !u.isActive).length;

  const matchTab = (u: User, t: Tab) => (t === "active" ? u.isActive : t === "inactive" ? !u.isActive : true);

  const filtered = useMemo(() => {
    if (!doctorsList) return undefined;
    const q = search.trim().toLowerCase();
    return doctorsList.filter(
      (u) =>
        matchTab(u, tab) &&
        (!q || [u.name, u.email, u.phone, u.hospital, u.specialization, u.regNumber, u.verificationCode].some((v) => (v ?? "").toLowerCase().includes(q))),
    );
  }, [doctorsList, tab, search]);

  const totalPages = filtered ? Math.max(1, Math.ceil(filtered.length / PAGE_SIZE)) : 1;
  const safePage = Math.min(page, totalPages);
  const sum = (k: "patients" | "assessments") => doctorsList?.reduce((n, u) => n + (u._count?.[k] ?? 0), 0);

  const closeRegister = () => {
    setRegistering(false);
    if (params.get("new")) router.replace("/users/");
  };

  const columns: Column<User>[] = [
    { key: "name", header: "Doctor", cell: (u) => <TwoLine primary={u.name} secondary={[u.degrees, u.specialization].filter(Boolean).join(" · ") || undefined} /> },
    { key: "contact", header: "Contact", cell: (u) => <TwoLine primary={u.phone ?? u.email ?? "—"} secondary={u.phone ? (u.email ?? undefined) : undefined} />, className: "max-lg:hidden" },
    { key: "hospital", header: "Hospital", cell: (u) => <span className="block max-w-56 truncate">{u.hospital ?? "—"}</span>, className: "max-xl:hidden" },
    { key: "patients", header: "Patients", align: "right", cell: (u) => formatNumber(u._count?.patients ?? 0) },
    { key: "assessments", header: "Assessments", align: "right", cell: (u) => formatNumber(u._count?.assessments ?? 0), className: "max-md:hidden" },
    { key: "code", header: "Code", cell: (u) => (u.verificationCode ? <span className="font-mono text-xs whitespace-nowrap">{u.verificationCode}</span> : <span className="text-subtle">—</span>), className: "max-xl:hidden" },
    {
      key: "status",
      header: "Status",
      cell: (u) => <ActiveBadge active={u.isActive} />,
    },
  ];

  return (
    <>
      <PageHeader
        title="Doctors"
        description="Registered doctors, qualifications, hospital affiliations, verification codes and clinical practice."
        actions={
          <Button onClick={() => setRegistering(true)}>
            <UserPlus /> Register doctor
          </Button>
        }
      />
      <StatCards
        items={[
          { id: "all", label: "Doctors", value: doctorsList ? formatNumber(doctorsCount) : null, icon: Stethoscope, onClick: () => setTab("all"), active: tab === "all" },
          { id: "active", label: "Active", value: doctorsList ? formatNumber(activeCount) : null, icon: ShieldCheck, tone: "success", onClick: () => setTab("active"), active: tab === "active" },
          { id: "inactive", label: "Disabled", value: doctorsList ? formatNumber(inactiveCount) : null, icon: UserX, tone: "danger", onClick: () => setTab("inactive"), active: tab === "inactive" },
          { id: "patients", label: "Patients", value: doctorsList ? formatNumber(sum("patients")) : null, icon: UsersRound, tone: "muted" },
        ]}
      />
      <ListCard
        tabs={
          <StatusTabs<Tab>
            value={tab}
            onValueChange={(v) => {
              setTab(v);
              setPage(1);
            }}
            items={[
              { value: "all", label: "All doctors", count: doctorsCount },
              { value: "active", label: "Active", count: activeCount },
              { value: "inactive", label: "Disabled", count: inactiveCount },
            ]}
          />
        }
        search={search}
        onSearch={(v) => {
          setSearch(v);
          setPage(1);
        }}
        searchPlaceholder="Name, phone, hospital or code"
        onRefresh={() => void query.refetch()}
        refreshing={query.isFetching}
        columns={columns}
        rows={filtered?.slice((safePage - 1) * PAGE_SIZE, safePage * PAGE_SIZE)}
        rowKey={(u) => u.id}
        onRowClick={(u) => setOpenId(u.id)}
        mobile={(u) => (
          <MobileRow
            title={u.name}
            trailing={`${formatNumber(u._count?.patients ?? 0)} pts`}
            meta={[u.phone ?? u.email, u.hospital].filter(Boolean).join(" · ")}
            badges={u.isActive ? null : <ActiveBadge active={false} />}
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
      {openId ? <DoctorPanel id={openId} onClose={() => setOpenId(null)} /> : null}
      {registering ? <RegisterDoctorPanel onClose={closeRegister} onCreated={(id) => setOpenId(id)} /> : null}
    </>
  );
}
