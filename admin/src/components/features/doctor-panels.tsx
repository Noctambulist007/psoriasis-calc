"use client";

import { useQuery } from "@tanstack/react-query";
import { CalendarDays, FileDown, Loader2, Mail, Phone, Plus } from "lucide-react";
import { useMemo, useState } from "react";
import { AssessmentPanel, PasiBadge } from "@/components/features/assessment-panel";
import { Field, FormGrid, SelectInput, TextArea, TextInput } from "@/components/shared/form";
import { SearchBox, TwoLine } from "@/components/shared/list-card";
import { ActiveBadge, Badge, KeyValue, SectionLabel, ShareList, useAction } from "@/components/shared/misc";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { SidePanel, SidePanelCancel, SidePanelFooter } from "@/components/ui/side-panel";
import { Skeleton } from "@/components/ui/skeleton";
import { toast } from "@/components/ui/sonner";
import { api, downloadPdf } from "@/lib/api";
import { formatDate, formatNumber } from "@/lib/format";
import type { DoctorCode, DoctorDetails, DoctorPatient, Gender } from "@/lib/types";
import { GENDER_LABEL, GENDER_OPTIONS, PSORIASIS_CATEGORIES, VISIT_LABEL } from "@/lib/vocab";
import { AddPatientPanel, PatientPanel } from "./patient-panel";

export { AddPatientPanel, PatientPanel };

/** One doctor's clinical hub: profile, stats, severity mix and their patients. */
export function DoctorPanel({ id, onClose }: { id: string; onClose: () => void }) {
  const query = useQuery({ queryKey: ["admin/doctors", id], queryFn: () => api.get<DoctorDetails>(`admin/doctors/${id}`) });
  const [search, setSearch] = useState("");
  const [category, setCategory] = useState("");
  const [openPatient, setOpenPatient] = useState<DoctorPatient | null>(null);
  const [adding, setAdding] = useState(false);
  const d = query.data;

  const patients = useMemo(() => {
    if (!d) return [];
    const q = search.trim().toLowerCase();
    return d.patients.filter(
      (p) => (!category || (p.category ?? "").toLowerCase().includes(category.toLowerCase().split(" ")[0])) && (!q || [p.name, p.mobileNumber].some((v) => (v ?? "").toLowerCase().includes(q))),
    );
  }, [d, search, category]);

  const doctor = d?.doctor;

  return (
    <SidePanel
      open
      onOpenChange={(o) => !o && onClose()}
      size="lg"
      title={doctor?.name ?? "Doctor"}
      subtitle={doctor ? [doctor.degrees, doctor.specialization].filter(Boolean).join(" · ") || "Doctor" : undefined}
      status={doctor ? doctor.role === "ADMIN" ? <Badge tone="info">Admin</Badge> : <ActiveBadge active={doctor.isActive} /> : null}
      headerActions={
        doctor?.phone ? (
          <Button variant="ghost" size="icon-sm" aria-label={`Call ${doctor.phone}`} nativeButton={false} render={<a href={`tel:${doctor.phone}`} />}>
            <Phone />
          </Button>
        ) : doctor?.email ? (
          <Button variant="ghost" size="icon-sm" aria-label={`Email ${doctor.email}`} nativeButton={false} render={<a href={`mailto:${doctor.email}`} />}>
            <Mail />
          </Button>
        ) : null
      }
    >
      {query.error ? (
        <p className="text-table text-danger">{query.error.message}</p>
      ) : !d || !doctor ? (
        <div className="flex flex-col gap-3">
          <Skeleton className="h-20 w-full" />
          <Skeleton className="h-40 w-full" />
        </div>
      ) : (
        <>
          <dl className="grid grid-cols-3 overflow-hidden rounded-xl border border-border sm:grid-cols-6">
            {[
              ["Patients", formatNumber(d.stats.totalPatients)],
              ["Visits", formatNumber(d.stats.totalAssessments)],
              ["Reports", formatNumber(d.stats.totalReports)],
              ["Avg PASI", d.stats.avgPasi.toFixed(1)],
              ["Avg BSA", `${d.stats.avgBsa.toFixed(1)}%`],
              ["Avg NAPSI", d.stats.avgNapsi.toFixed(1)],
            ].map(([label, value]) => (
              <div key={label} className="flex flex-col gap-0.5 px-4 py-3 shadow-[inset_-1px_-1px_0_var(--border-subtle)]">
                <dt className="text-xs text-muted-foreground">{label}</dt>
                <dd className="text-md font-semibold text-strong tabular-nums">{value}</dd>
              </div>
            ))}
          </dl>

          <div className="grid gap-5 sm:grid-cols-2">
            <KeyValue
              items={[
                { label: "Phone", value: doctor.phone ?? "—" },
                { label: "Email", value: doctor.email ?? "—" },
                { label: "Hospital", value: doctor.hospital ?? "—" },
                { label: "Reg. no.", value: doctor.regNumber ?? "—" },
                { label: "Code", value: doctor.verificationCode ? <span className="font-mono">{doctor.verificationCode}</span> : "—" },
                { label: "Joined", value: formatDate(doctor.createdAt) },
              ]}
            />
            <div className="flex flex-col gap-2">
              <SectionLabel>Latest PASI severity</SectionLabel>
              <ShareList
                format={formatNumber}
                items={[
                  { label: "Mild (< 10)", value: d.stats.severityBreakdown.mild },
                  { label: "Moderate (10–15)", value: d.stats.severityBreakdown.moderate },
                  { label: "Severe (> 15)", value: d.stats.severityBreakdown.severe },
                ]}
              />
            </div>
          </div>

          <div className="flex flex-col gap-3">
            <div className="flex items-center justify-between gap-2">
              <SectionLabel>Patients · {formatNumber(patients.length)}</SectionLabel>
              <Button size="sm" variant="outline" onClick={() => setAdding(true)}>
                <Plus /> Add patient
              </Button>
            </div>
            <div className="flex flex-wrap items-center gap-2">
              <SearchBox value={search} onChange={setSearch} placeholder="Patient name or phone" className="sm:w-60" />
              <SelectInput
                size="sm"
                value={category}
                onValueChange={setCategory}
                placeholder="All categories"
                label="Category"
                clearable
                options={PSORIASIS_CATEGORIES}
              />
            </div>
            {patients.length === 0 ? (
              <p className="py-6 text-center text-table text-muted-foreground">{d.patients.length ? "No patients match." : "This doctor has no patients yet."}</p>
            ) : (
              <ul className="-mx-5 phone:-mx-4">
                {patients.map((p) => (
                  <li key={p.id}>
                    <button
                      type="button"
                      onClick={() => setOpenPatient(p)}
                      className="flex w-full items-center gap-3 border-t border-border px-5 py-3 text-left outline-none hover:bg-surface-hover focus-visible:bg-surface-hover active:bg-surface-active phone:px-4"
                    >
                      <TwoLine
                        primary={p.name}
                        secondary={[p.category, p.mobileNumber, `${p.assessmentsCount} visit${p.assessmentsCount === 1 ? "" : "s"}`].filter(Boolean).join(" · ")}
                        className="flex-1"
                      />
                      {p.latestAssessment ? (
                        <div className="flex shrink-0 flex-col items-end gap-1">
                          <span className="text-kv font-semibold text-strong tabular-nums">PASI {p.latestAssessment.pasiScore.toFixed(1)}</span>
                          <PasiBadge score={p.latestAssessment.pasiScore} />
                        </div>
                      ) : (
                        <span className="shrink-0 text-xs text-subtle">No visits</span>
                      )}
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </div>
        </>
      )}
      {openPatient ? <PatientPanel patient={openPatient} onClose={() => setOpenPatient(null)} /> : null}
      {adding && doctor ? <AddPatientPanel doctorId={doctor.id} doctorName={doctor.name} onClose={() => setAdding(false)} /> : null}
    </SidePanel>
  );
}

type DoctorForm = {
  code: string;
  name: string;
  phone: string;
  email: string;
  password: string;
  specialization: string;
  hospital: string;
  degrees: string;
  regNumber: string;
};

/** Registers a doctor through the same endpoint the app uses (always a DOCTOR account). */
export function RegisterDoctorPanel({ onClose, onCreated }: { onClose: () => void; onCreated: (id: string) => void }) {
  const empty: DoctorForm = { code: "", name: "", phone: "", email: "", password: "", specialization: "", hospital: "", degrees: "", regNumber: "" };
  const [f, setF] = useState(empty);
  const [touched, setTouched] = useState(false);
  const set = <K extends keyof DoctorForm>(k: K, v: string) => setF((x) => ({ ...x, [k]: v }));
  const codes = useQuery({ queryKey: ["admin/doctor-codes"], queryFn: () => api.get<DoctorCode[]>("admin/doctor-codes") });

  const errors = {
    code: !f.code ? "Pick a verification code." : null,
    name: !f.name.trim() ? "Name is required." : null,
    contact: !f.phone.trim() && !f.email.trim() ? "Enter a phone number or an email." : null,
    email: f.email.trim() && !/^\S+@\S+\.\S+$/.test(f.email.trim()) ? "Enter a valid email." : null,
    password: f.password.length < 6 ? "At least 6 characters." : null,
  };
  const valid = Object.values(errors).every((e) => !e);

  const save = useAction(
    () =>
      api.post<{ user: { id: string } }>("auth/register", {
        code: f.code,
        name: f.name.trim(),
        password: f.password,
        ...Object.fromEntries((["phone", "email", "specialization", "hospital", "degrees", "regNumber"] as const).map((k) => [k, f[k].trim()]).filter(([, v]) => v)),
      }),
    {
      success: "Doctor registered",
      invalidate: [["dashboard"], ["admin/doctor-codes"]],
      onSuccess: (r) => {
        onClose();
        onCreated(r.user.id);
      },
    },
  );

  const err = (k: keyof typeof errors) => (touched ? errors[k] : null);

  return (
    <SidePanel
      open
      onOpenChange={(o) => !o && onClose()}
      size="md"
      title="Register doctor"
      subtitle="They sign in to the app with this phone or email"
      dirty={JSON.stringify(f) !== JSON.stringify(empty) && !save.isSuccess}
      footer={
        <SidePanelFooter>
          <SidePanelCancel>Cancel</SidePanelCancel>
          <Button
            disabled={save.isPending}
            onClick={() => {
              setTouched(true);
              if (valid) save.mutate(undefined);
            }}
          >
            Register
          </Button>
        </SidePanelFooter>
      }
    >
      <FormGrid>
        <Field label="Verification code" required error={err("code")} className="sm:col-span-2" hint="Any existing code works; it can be shared.">
          {(id) => (
            <SelectInput
              id={id}
              label="Verification code"
              value={f.code}
              onValueChange={(v) => set("code", v)}
              placeholder={codes.isLoading ? "Loading codes…" : "Pick a code"}
              options={(codes.data ?? []).map((c) => ({ value: c.code, label: c.code, description: c.notes ?? (c.usageCount ? `${c.usageCount} doctor(s)` : "Unused"), keywords: c.notes ?? "" }))}
            />
          )}
        </Field>
        <Field label="Full name" required error={err("name")} className="sm:col-span-2">
          {(id) => <TextInput id={id} value={f.name} onValueChange={(v) => set("name", v)} placeholder="Dr. Full Name" />}
        </Field>
        <Field label="Phone" error={err("contact")}>
          {(id) => <TextInput id={id} inputMode="tel" value={f.phone} onValueChange={(v) => set("phone", v)} placeholder="017XXXXXXXX" />}
        </Field>
        <Field label="Email" error={err("email")}>
          {(id) => <TextInput id={id} type="email" value={f.email} onValueChange={(v) => set("email", v)} />}
        </Field>
        <Field label="Password" required error={err("password")} className="sm:col-span-2" hint="Share it with the doctor securely; they can't see it here later.">
          {(id) => <TextInput id={id} type="text" autoComplete="new-password" value={f.password} onValueChange={(v) => set("password", v)} />}
        </Field>
        <Field label="Degrees">{(id) => <TextInput id={id} value={f.degrees} onValueChange={(v) => set("degrees", v)} placeholder="MBBS, FCPS (Derm)" />}</Field>
        <Field label="Specialization">{(id) => <TextInput id={id} value={f.specialization} onValueChange={(v) => set("specialization", v)} />}</Field>
        <Field label="Hospital">{(id) => <TextInput id={id} value={f.hospital} onValueChange={(v) => set("hospital", v)} />}</Field>
        <Field label="Registration no.">{(id) => <TextInput id={id} value={f.regNumber} onValueChange={(v) => set("regNumber", v)} placeholder="BMDC A-12345" />}</Field>
      </FormGrid>
    </SidePanel>
  );
}
