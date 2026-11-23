"use client";

import { useQuery } from "@tanstack/react-query";
import { Copy, KeyRound, Plus, UserCheck, UsersRound, CircleDashed } from "lucide-react";
import { useMemo, useState } from "react";
import { Field, FormGrid, NumberInput, TextInput } from "@/components/shared/form";
import { ListCard, MobileRow, TwoLine, type Column } from "@/components/shared/list-card";
import { Badge, KeyValue, SectionLabel, useAction } from "@/components/shared/misc";
import { Button } from "@/components/ui/button";
import { PageHeader } from "@/components/ui/page-header";
import { SidePanel, SidePanelCancel, SidePanelFooter } from "@/components/ui/side-panel";
import { toast } from "@/components/ui/sonner";
import { StatCards } from "@/components/ui/stat-cards";
import { StatusTabs } from "@/components/ui/status-tabs";
import { api } from "@/lib/api";
import { formatDate, formatNumber } from "@/lib/format";
import type { DoctorCode } from "@/lib/types";

type Tab = "all" | "available" | "used";
const PAGE_SIZE = 25;
// No 0/O/1/I so codes read cleanly over the phone.
const ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

function randomCode(prefix: string) {
  const bytes = crypto.getRandomValues(new Uint8Array(6));
  return `${prefix}-${Array.from(bytes, (b) => ALPHABET[b % ALPHABET.length]).join("")}`;
}

function copy(code: string) {
  void navigator.clipboard.writeText(code).then(
    () => toast.success(`Copied ${code}`),
    () => toast.error("Couldn't copy. Select the code and copy it manually."),
  );
}

export default function DoctorCodesPage() {
  const [tab, setTab] = useState<Tab>("all");
  const [search, setSearch] = useState("");
  const [page, setPage] = useState(1);
  const [creating, setCreating] = useState(false);
  const [open, setOpen] = useState<DoctorCode | null>(null);

  const query = useQuery({ queryKey: ["admin/doctor-codes"], queryFn: () => api.get<DoctorCode[]>("admin/doctor-codes") });
  const all = query.data;

  const filtered = useMemo(() => {
    if (!all) return undefined;
    const q = search.trim().toLowerCase();
    return all.filter(
      (c) =>
        (tab === "all" || (tab === "used") === c.usageCount > 0) &&
        (!q || c.code.toLowerCase().includes(q) || (c.notes ?? "").toLowerCase().includes(q) || c.registeredDoctors.some((d) => d.name.toLowerCase().includes(q))),
    );
  }, [all, tab, search]);
  const totalPages = filtered ? Math.max(1, Math.ceil(filtered.length / PAGE_SIZE)) : 1;
  const safePage = Math.min(page, totalPages);

  const used = all?.filter((c) => c.usageCount > 0).length ?? 0;
  const registrations = all?.reduce((n, c) => n + c.usageCount, 0) ?? 0;

  const columns: Column<DoctorCode>[] = [
    {
      key: "code",
      header: "Code",
      cell: (c) => (
        <span className="flex items-center gap-1.5">
          <span className="font-mono text-kv font-medium text-strong">{c.code}</span>
          <Button
            variant="ghost"
            size="icon-xs"
            aria-label={`Copy ${c.code}`}
            onClick={(e) => {
              e.stopPropagation();
              copy(c.code);
            }}
          >
            <Copy />
          </Button>
        </span>
      ),
    },
    { key: "notes", header: "Notes", cell: (c) => <span className="block max-w-72 truncate">{c.notes ?? "—"}</span>, className: "max-lg:hidden" },
    {
      key: "doctors",
      header: "Registered doctors",
      cell: (c) =>
        c.usageCount === 0 ? (
          <span className="text-subtle">None yet</span>
        ) : (
          <TwoLine primary={c.registeredDoctors[0]?.name} secondary={c.usageCount > 1 ? `+${c.usageCount - 1} more` : (c.registeredDoctors[0]?.hospital ?? undefined)} />
        ),
    },
    { key: "created", header: "Created", cell: (c) => formatDate(c.createdAt), className: "max-xl:hidden" },
    { key: "status", header: "Status", cell: (c) => <Badge tone={c.usageCount > 0 ? "info" : "success"}>{c.usageCount > 0 ? `In use · ${c.usageCount}` : "Available"}</Badge> },
  ];

  return (
    <>
      <PageHeader
        title="Doctor codes"
        description="Invitation codes doctors enter to register in the app. A code can be shared with several doctors."
        actions={
          <Button onClick={() => setCreating(true)}>
            <Plus /> Generate codes
          </Button>
        }
      />
      <StatCards
        items={[
          { id: "total", label: "Codes", value: all ? formatNumber(all.length) : null, icon: KeyRound, onClick: () => setTab("all"), active: tab === "all" },
          { id: "used", label: "In use", value: all ? formatNumber(used) : null, icon: UserCheck, tone: "neutral", onClick: () => setTab("used"), active: tab === "used" },
          { id: "free", label: "Available", value: all ? formatNumber(all.length - used) : null, icon: CircleDashed, tone: "success", onClick: () => setTab("available"), active: tab === "available" },
          { id: "regs", label: "Doctors registered", value: all ? formatNumber(registrations) : null, icon: UsersRound, tone: "muted" },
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
              { value: "all", label: "All", count: all?.length },
              { value: "available", label: "Available", count: all ? all.length - used : undefined },
              { value: "used", label: "In use", count: all ? used : undefined },
            ]}
          />
        }
        search={search}
        onSearch={(v) => {
          setSearch(v);
          setPage(1);
        }}
        searchPlaceholder="Code, note or doctor"
        onRefresh={() => void query.refetch()}
        refreshing={query.isFetching}
        columns={columns}
        rows={filtered?.slice((safePage - 1) * PAGE_SIZE, safePage * PAGE_SIZE)}
        rowKey={(c) => c.id}
        onRowClick={setOpen}
        mobile={(c) => (
          <MobileRow
            title={<span className="font-mono">{c.code}</span>}
            meta={c.usageCount > 0 ? c.registeredDoctors.map((d) => d.name).join(", ") : (c.notes ?? "Not used yet")}
            badges={<Badge tone={c.usageCount > 0 ? "info" : "success"}>{c.usageCount > 0 ? `In use · ${c.usageCount}` : "Available"}</Badge>}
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
      {creating ? <GeneratePanel onClose={() => setCreating(false)} /> : null}
      {open ? <CodePanel code={open} onClose={() => setOpen(null)} /> : null}
    </>
  );
}

function GeneratePanel({ onClose }: { onClose: () => void }) {
  const [prefix, setPrefix] = useState("DOC");
  const [count, setCount] = useState("5");
  const [notes, setNotes] = useState("");
  const n = Math.min(100, Math.max(1, Number(count) || 0));
  const cleanPrefix = prefix.trim().toUpperCase().replace(/[^A-Z0-9-]/g, "") || "DOC";

  const generate = useAction(
    () =>
      api.post<{ createdCount: number; createdCodes: string[] }>("admin/doctor-codes", {
        codes: Array.from({ length: n }, () => randomCode(cleanPrefix)),
        notes: notes.trim() || undefined,
      }),
    {
      success: (r) => `${r.createdCount} code${r.createdCount === 1 ? "" : "s"} created`,
      invalidate: [["admin/doctor-codes"], ["dashboard"]],
      onSuccess: (r) => {
        if (r.createdCodes.length) void navigator.clipboard?.writeText(r.createdCodes.join("\n")).catch(() => undefined);
        onClose();
      },
    },
  );

  return (
    <SidePanel
      open
      onOpenChange={(o) => !o && onClose()}
      size="sm"
      title="Generate codes"
      subtitle="New codes are copied to your clipboard"
      footer={
        <SidePanelFooter>
          <SidePanelCancel>Cancel</SidePanelCancel>
          <Button onClick={() => generate.mutate(undefined)} disabled={generate.isPending}>
            Generate {n}
          </Button>
        </SidePanelFooter>
      }
    >
      <FormGrid>
        <Field label="Prefix" hint={`Codes look like ${cleanPrefix}-7KQ2MX`}>
          {(id) => <TextInput id={id} value={prefix} onValueChange={setPrefix} maxLength={12} />}
        </Field>
        <Field label="How many" hint="1 to 100">
          {(id) => <NumberInput id={id} value={count} onValueChange={setCount} />}
        </Field>
        <Field label="Notes" className="sm:col-span-2" hint="Who the codes are for, e.g. Dhaka dermatology conference.">
          {(id) => <TextInput id={id} value={notes} onValueChange={setNotes} maxLength={190} />}
        </Field>
      </FormGrid>
    </SidePanel>
  );
}

function CodePanel({ code, onClose }: { code: DoctorCode; onClose: () => void }) {
  return (
    <SidePanel
      open
      onOpenChange={(o) => !o && onClose()}
      size="md"
      title={<span className="font-mono">{code.code}</span>}
      subtitle={code.notes ?? undefined}
      status={<Badge tone={code.usageCount > 0 ? "info" : "success"}>{code.usageCount > 0 ? "In use" : "Available"}</Badge>}
      headerActions={
        <Button variant="ghost" size="icon-sm" aria-label="Copy code" onClick={() => copy(code.code)}>
          <Copy />
        </Button>
      }
    >
      <KeyValue
        items={[
          { label: "Created", value: formatDate(code.createdAt) },
          { label: "Last used", value: code.usedAt ? formatDate(code.usedAt) : "Never" },
          { label: "Doctors registered", value: formatNumber(code.usageCount) },
        ]}
      />
      <div className="flex flex-col gap-2">
        <SectionLabel>Registered doctors</SectionLabel>
        {code.registeredDoctors.length === 0 ? (
          <p className="text-table text-muted-foreground">No doctor has used this code yet.</p>
        ) : (
          <ul className="-mx-5 phone:-mx-4">
            {code.registeredDoctors.map((d) => (
              <li key={d.id} className="flex items-center gap-3 border-t border-border px-5 py-2.5 phone:px-4">
                <TwoLine primary={d.name} secondary={[d.phone ?? d.email, d.hospital].filter(Boolean).join(" · ")} className="flex-1" />
                <span className="shrink-0 text-xs text-muted-foreground">{formatDate(d.createdAt)}</span>
              </li>
            ))}
          </ul>
        )}
      </div>
    </SidePanel>
  );
}
