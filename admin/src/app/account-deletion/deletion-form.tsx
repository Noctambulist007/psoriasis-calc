"use client";

import { CheckCircle2, Loader2 } from "lucide-react";
import { useState, type FormEvent } from "react";
import { Field, FormGrid, SelectInput, TextArea, TextInput } from "@/components/shared/form";
import { Button } from "@/components/ui/button";
import { api } from "@/lib/api";

const REASONS = [
  "No longer practicing / account closing",
  "Switching to another tool",
  "Privacy concerns",
  "Created the account by mistake",
  "Other",
].map((r) => ({ value: r, label: r }));

export function DeletionForm() {
  const [f, setF] = useState({ phone: "", name: "", email: "", regNumber: "", reason: REASONS[0].value, notes: "" });
  const [touched, setTouched] = useState(false);
  const [pending, setPending] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [done, setDone] = useState<{ requestId: string; message: string } | null>(null);
  const set = (k: keyof typeof f, v: string) => setF((x) => ({ ...x, [k]: v }));

  const missing = { phone: !f.phone.trim(), name: !f.name.trim() };

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    setTouched(true);
    setError(null);
    if (missing.phone || missing.name) return;
    setPending(true);
    try {
      const res = await api.post<{ requestId: string; message: string }>("auth/deletion-request", {
        phone: f.phone.trim(),
        name: f.name.trim(),
        reason: f.reason,
        ...(f.email.trim() ? { email: f.email.trim() } : {}),
        ...(f.regNumber.trim() ? { regNumber: f.regNumber.trim() } : {}),
        ...(f.notes.trim() ? { notes: f.notes.trim() } : {}),
      });
      setDone(res);
    } catch (err) {
      setError((err as Error).message);
    } finally {
      setPending(false);
    }
  };

  if (done) {
    return (
      <section role="status" className="flex flex-col gap-3 rounded-2xl border border-success/30 bg-success-subtle p-6 phone:p-5">
        <span className="flex items-center gap-2 text-md font-semibold text-strong">
          <CheckCircle2 className="size-5 text-success" /> Request received
        </span>
        <p className="text-kv text-body">{done.message}</p>
        <p className="text-kv text-body">
          Reference: <span className="font-mono font-medium text-strong">{done.requestId}</span>. Keep it in case you contact support.
        </p>
      </section>
    );
  }

  return (
    <form onSubmit={submit} noValidate className="flex flex-col gap-5 rounded-2xl border border-border bg-card p-6 phone:p-5">
      <FormGrid>
        <Field label="Registered phone" required error={touched && missing.phone ? "Enter the phone number on your account." : null}>
          {(id) => <TextInput id={id} inputMode="tel" autoComplete="tel" value={f.phone} onValueChange={(v) => set("phone", v)} placeholder="e.g. 01712345678" />}
        </Field>
        <Field label="Full name" required error={touched && missing.name ? "Enter your name." : null}>
          {(id) => <TextInput id={id} autoComplete="name" value={f.name} onValueChange={(v) => set("name", v)} placeholder="Dr. Full Name" />}
        </Field>
        <Field label="Registered email">
          {(id) => <TextInput id={id} type="email" autoComplete="email" value={f.email} onValueChange={(v) => set("email", v)} placeholder="doctor@example.com" />}
        </Field>
        <Field label="Registration / license no.">{(id) => <TextInput id={id} value={f.regNumber} onValueChange={(v) => set("regNumber", v)} placeholder="e.g. A-12345" />}</Field>
        <Field label="Reason" className="sm:col-span-2">
          {(id) => <SelectInput id={id} label="Reason" value={f.reason} onValueChange={(v) => set("reason", v)} options={REASONS} />}
        </Field>
        <Field label="Notes" className="sm:col-span-2">
          {(id) => <TextArea id={id} value={f.notes} onValueChange={(v) => set("notes", v)} placeholder="Anything we should know" maxLength={1000} />}
        </Field>
      </FormGrid>
      {error ? (
        <p role="alert" className="rounded-lg bg-danger-subtle px-3.5 py-2.5 text-table text-danger">
          {error}
        </p>
      ) : null}
      <Button type="submit" variant="destructive" size="lg" disabled={pending} className="self-start phone:w-full">
        {pending ? <Loader2 className="animate-spin" /> : null} Request permanent deletion
      </Button>
    </form>
  );
}
