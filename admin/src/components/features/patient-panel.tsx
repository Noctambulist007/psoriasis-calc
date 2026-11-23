"use client";

import { useQuery } from "@tanstack/react-query";
import { CalendarDays, FileDown, Loader2, Phone, Stethoscope, UserRound } from "lucide-react";
import { useState } from "react";
import { AssessmentPanel, PasiBadge } from "@/components/features/assessment-panel";
import { DateInput, Field, FormGrid, SelectInput, TextArea, TextInput } from "@/components/shared/form";
import { ActiveBadge, KeyValue, SectionLabel, useAction } from "@/components/shared/misc";
import { Button } from "@/components/ui/button";
import { SidePanel, SidePanelCancel, SidePanelFooter } from "@/components/ui/side-panel";
import { Skeleton } from "@/components/ui/skeleton";
import { toast } from "@/components/ui/sonner";
import { api, downloadPdf } from "@/lib/api";
import { formatDate, formatNumber } from "@/lib/format";
import { useDashboard } from "@/lib/queries";
import type { Assessment, DoctorPatient, Gender, PatientWithDetails } from "@/lib/types";
import { GENDER_LABEL, GENDER_OPTIONS, PSORIASIS_CATEGORIES, TREATMENT_PROTOCOL_OPTIONS, VISIT_LABEL } from "@/lib/vocab";

export function ageInYears(dob: string | null | undefined): number | null {
  if (!dob) return null;
  const d = new Date(dob);
  if (Number.isNaN(d.getTime())) return null;
  const diff = Date.now() - d.getTime();
  return Math.max(0, Math.floor(diff / (365.25 * 24 * 3600 * 1000)));
}

interface PatientPanelProps {
  id?: string;
  patient?: PatientWithDetails | DoctorPatient | null;
  onClose: () => void;
}

/** One patient's profile, visit timeline, attending doctor, and clinical PDF exports. */
export function PatientPanel({ id, patient: initialPatient, onClose }: PatientPanelProps) {
  const patientId = id || initialPatient?.id;
  const query = useQuery({
    queryKey: ["patient", patientId],
    queryFn: () => api.get<PatientWithDetails>(`patients/${patientId}`),
    enabled: Boolean(patientId && (!initialPatient || !initialPatient.assessments)),
  });

  const p = (query.data || initialPatient) as (PatientWithDetails | DoctorPatient) | undefined;
  const [busy, setBusy] = useState<string | null>(null);
  const [openAssessment, setOpenAssessment] = useState<string | null>(null);

  const download = async (key: string, path: string, filename: string) => {
    setBusy(key);
    try {
      await downloadPdf(path, filename);
    } catch (err) {
      toast.error((err as Error).message);
    } finally {
      setBusy(null);
    }
  };

  const safeName = p ? p.name.replace(/\s+/g, "_") : "Patient";
  const age = ageInYears(p?.dateOfBirth);
  const assessmentsCount = p?.assessments?.length ?? (p as any)?.assessmentsCount ?? 0;

  return (
    <SidePanel
      open
      onOpenChange={(o) => !o && onClose()}
      size="md"
      title={p?.name ?? "Patient"}
      subtitle={[p?.category, p?.subcategory].filter(Boolean).join(" · ") || "Patient profile"}
      headerActions={
        p ? (
          <Button
            variant="outline"
            size="sm"
            disabled={busy === "long" || assessmentsCount === 0}
            onClick={() =>
              void download("long", `reports/patient/${p.id}/download`, `PAC_Easy_Longitudinal_${safeName}.pdf`)
            }
          >
            {busy === "long" ? <Loader2 className="animate-spin" /> : <FileDown />} 16-week PDF
          </Button>
        ) : null
      }
    >
      {query.isLoading && !p ? (
        <div className="flex flex-col gap-3">
          <Skeleton className="h-20 w-full" />
          <Skeleton className="h-40 w-full" />
        </div>
      ) : query.error && !p ? (
        <p className="text-table text-danger">{(query.error as Error).message}</p>
      ) : !p ? (
        <p className="text-table text-muted-foreground">Patient not found.</p>
      ) : (
        <>
          <KeyValue
            items={[
              { label: "Phone", value: p.mobileNumber ?? "—" },
              { label: "Gender", value: p.gender ? GENDER_LABEL[p.gender] : "—" },
              { label: "Age", value: age !== null ? `${age} years` : "—" },
              {
                label: "Attending doctor",
                value:
                  "user" in p && p.user?.name ? (
                    <span className="font-medium text-strong">
                      {p.user.name}
                      {p.user.hospital ? <span className="block text-xs text-muted-foreground">{p.user.hospital}</span> : null}
                    </span>
                  ) : (
                    "—"
                  ),
              },
              { label: "Category", value: p.category ?? "—" },
              { label: "Subcategory", value: p.subcategory ?? "—" },
              { label: "First treatment", value: p.firstTreatment ?? "—" },
              { label: "Second treatment", value: p.secondTreatment ?? "—" },
              { label: "Notes", value: p.notes ?? "—" },
              { label: "Registered", value: formatDate(p.createdAt) },
            ]}
          />

          <div className="flex flex-col gap-2">
            <SectionLabel>Visits · {p.assessments?.length ?? 0}</SectionLabel>
            {!p.assessments || p.assessments.length === 0 ? (
              <p className="text-table text-muted-foreground">No visits recorded yet.</p>
            ) : (
              <ol className="relative ml-2 flex flex-col border-l-2 border-border">
                {p.assessments.map((a: Assessment) => (
                  <li key={a.id} className="relative pb-3 pl-5 last:pb-0">
                    <span aria-hidden className="absolute top-3.5 -left-[7px] size-3 rounded-full border-2 border-card bg-primary" />
                    <div className="flex items-center gap-3 rounded-xl border border-border px-3.5 py-2.5">
                      <button
                        type="button"
                        onClick={() => setOpenAssessment(a.id)}
                        className="flex min-w-0 flex-1 flex-col gap-0.5 text-left outline-none"
                      >
                        <span className="flex items-center gap-2 text-kv font-medium text-strong">
                          {VISIT_LABEL[a.visitType] ?? a.visitType}
                          <PasiBadge score={a.pasiScore} />
                        </span>
                        <span className="flex items-center gap-1.5 text-xs text-muted-foreground tabular-nums">
                          <CalendarDays className="size-3" aria-hidden />
                          {formatDate(a.visitDate)} · PASI {a.pasiScore.toFixed(1)} · BSA {a.bsaTotal.toFixed(1)}% · NAPSI {a.napsiTotal}
                          {a.dlqiScore !== null ? ` · DLQI ${a.dlqiScore}` : ""}
                        </span>
                      </button>
                      {a.report ? (
                        <Button
                          variant="ghost"
                          size="icon-sm"
                          aria-label="Download visit report"
                          disabled={busy === a.id}
                          onClick={() =>
                            void download(
                              a.id,
                              `reports/${a.report!.id}/download`,
                              `PAC_Easy_${safeName}_${a.visitType}.pdf`,
                            )
                          }
                        >
                          {busy === a.id ? <Loader2 className="animate-spin" /> : <FileDown />}
                        </Button>
                      ) : null}
                    </div>
                  </li>
                ))}
              </ol>
            )}
          </div>
        </>
      )}
      {openAssessment ? <AssessmentPanel id={openAssessment} onClose={() => setOpenAssessment(null)} /> : null}
    </SidePanel>
  );
}

type PatientForm = {
  doctorId: string;
  name: string;
  mobileNumber: string;
  gender: Gender | "";
  dateOfBirth: string;
  category: string;
  subcategory: string;
  firstTreatment: string;
  secondTreatment: string;
  notes: string;
};

interface AddPatientPanelProps {
  doctorId?: string;
  doctorName?: string;
  onClose: () => void;
  onCreated?: (id: string) => void;
}

/** Registers a new patient, with either a pre-assigned doctor or doctor picker. */
export function AddPatientPanel({ doctorId: initialDoctorId, doctorName, onClose, onCreated }: AddPatientPanelProps) {
  const dashboard = useDashboard();
  const doctors = (dashboard.data?.usersList ?? []).filter((u) => u.role === "DOCTOR");

  const empty: PatientForm = {
    doctorId: initialDoctorId || (doctors[0]?.id ?? ""),
    name: "",
    mobileNumber: "",
    gender: "",
    dateOfBirth: "",
    category: "",
    subcategory: "",
    firstTreatment: "",
    secondTreatment: "",
    notes: "",
  };

  const [f, setF] = useState(empty);
  const [touched, setTouched] = useState(false);
  const set = <K extends keyof PatientForm>(k: K, v: PatientForm[K]) => setF((x) => ({ ...x, [k]: v }));

  const activeDoctorId = initialDoctorId || f.doctorId;

  const save = useAction(
    () =>
      api.post("patients", {
        doctorId: activeDoctorId,
        name: f.name.trim(),
        ...Object.fromEntries(
          (
            [
              "mobileNumber",
              "gender",
              "dateOfBirth",
              "category",
              "subcategory",
              "firstTreatment",
              "secondTreatment",
              "notes",
            ] as const
          )
            .map((k) => [k, f[k].trim()])
            .filter(([, v]) => v),
        ),
      }),
    {
      success: "Patient registered successfully",
      invalidate: [["patients"], ["admin/doctors", activeDoctorId], ["dashboard"]],
      onSuccess: (res: any) => {
        if (res?.id && onCreated) onCreated(res.id);
        onClose();
      },
    },
  );

  const selectedDoc = doctors.find((d) => d.id === activeDoctorId);

  return (
    <SidePanel
      open
      onOpenChange={(o) => !o && onClose()}
      size="md"
      title="Register patient"
      subtitle={doctorName ? `Under ${doctorName}` : "New clinical patient"}
      dirty={JSON.stringify(f) !== JSON.stringify(empty) && !save.isSuccess}
      footer={
        <SidePanelFooter>
          <SidePanelCancel>Cancel</SidePanelCancel>
          <Button
            disabled={save.isPending}
            onClick={() => {
              setTouched(true);
              if (f.name.trim() && activeDoctorId) save.mutate(undefined);
            }}
          >
            {save.isPending ? <Loader2 className="animate-spin" /> : null}
            Register patient
          </Button>
        </SidePanelFooter>
      }
    >
      <FormGrid>
        {!initialDoctorId ? (
          <Field
            label="Attending doctor"
            required
            error={touched && !activeDoctorId ? "Doctor is required." : null}
            className="sm:col-span-2"
          >
            {(id) => (
              <SelectInput
                id={id}
                label="Attending doctor"
                value={activeDoctorId}
                onValueChange={(v) => set("doctorId", v)}
                options={doctors.map((d) => ({
                  value: d.id,
                  label: `${d.name}${d.hospital ? ` (${d.hospital})` : ""}`,
                }))}
              />
            )}
          </Field>
        ) : null}

        <Field label="Full name" required error={touched && !f.name.trim() ? "Full name is required." : null} className="sm:col-span-2">
          {(id) => <TextInput id={id} value={f.name} onValueChange={(v) => set("name", v)} placeholder="e.g. Mohammad Ali" />}
        </Field>
        <Field label="Mobile number">
          {(id) => <TextInput id={id} inputMode="tel" value={f.mobileNumber} onValueChange={(v) => set("mobileNumber", v)} placeholder="017XXXXXXXX" />}
        </Field>
        <Field label="Date of birth">
          {(id) => (
            <DateInput
              id={id}
              label="Date of birth"
              value={f.dateOfBirth}
              onValueChange={(v) => set("dateOfBirth", v)}
              placeholder="Select birth date"
              maxDate={new Date().toISOString().split("T")[0]}
            />
          )}
        </Field>
        <Field label="Gender">
          {(id) => <SelectInput id={id} label="Gender" value={f.gender} onValueChange={(v) => set("gender", v as Gender)} options={GENDER_OPTIONS} />}
        </Field>
        <Field label="Category">
          {(id) => <SelectInput id={id} label="Category" value={f.category} onValueChange={(v) => set("category", v)} options={PSORIASIS_CATEGORIES} />}
        </Field>
        <Field label="Subcategory" className="sm:col-span-2">
          {(id) => <TextInput id={id} value={f.subcategory} onValueChange={(v) => set("subcategory", v)} placeholder="e.g. Scalp & palmoplantar" />}
        </Field>
        <Field label="First treatment preset" className="sm:col-span-2">
          {(id) => (
            <SelectInput
              id={id}
              label="First treatment preset"
              placeholder="Search treatment catalog (e.g. Topical, Biologic, Methotrexate)..."
              value=""
              onValueChange={(v) => {
                if (v) set("firstTreatment", v);
              }}
              options={TREATMENT_PROTOCOL_OPTIONS}
              clearable
            />
          )}
        </Field>
        <Field label="First treatment details" className="sm:col-span-2">
          {(id) => <TextArea id={id} value={f.firstTreatment} onValueChange={(v) => set("firstTreatment", v)} placeholder="e.g. Clobetasol propionate (0.05% cream/ointment) BD" />}
        </Field>

        <Field label="Second treatment preset" className="sm:col-span-2">
          {(id) => (
            <SelectInput
              id={id}
              label="Second treatment preset"
              placeholder="Search treatment catalog..."
              value=""
              onValueChange={(v) => {
                if (v) set("secondTreatment", v);
              }}
              options={TREATMENT_PROTOCOL_OPTIONS}
              clearable
            />
          )}
        </Field>
        <Field label="Second treatment details" className="sm:col-span-2">
          {(id) => <TextArea id={id} value={f.secondTreatment} onValueChange={(v) => set("secondTreatment", v)} placeholder="Secondary or adjunctive regimen" />}
        </Field>
        <Field label="Clinical notes" className="sm:col-span-2">
          {(id) => <TextInput id={id} value={f.notes} onValueChange={(v) => set("notes", v)} maxLength={190} placeholder="Relevant medical or family history" />}
        </Field>
      </FormGrid>
    </SidePanel>
  );
}
