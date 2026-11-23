"use client";

import { useQuery } from "@tanstack/react-query";
import { Download, ShieldAlert, Smartphone } from "lucide-react";
import { useState } from "react";
import { Field, FormGrid, NumberInput, SwitchRow, TextArea, TextInput } from "@/components/shared/form";
import { Badge, Panel, useAction } from "@/components/shared/misc";
import { Button } from "@/components/ui/button";
import { ErrorState } from "@/components/ui/error-state";
import { PageHeader } from "@/components/ui/page-header";
import { Skeleton } from "@/components/ui/skeleton";
import { StatusTabs } from "@/components/ui/status-tabs";
import { api } from "@/lib/api";
import { formatDateTime } from "@/lib/format";
import type { AppVersionConfig } from "@/lib/types";

type Platform = "android" | "ios";
type Form = {
  latestVersion: string;
  latestBuildNumber: string;
  minRequiredVersion: string;
  minRequiredBuildNumber: string;
  forceUpdate: boolean;
  updateUrl: string;
  title: string;
  message: string;
  releaseNotes: string;
};

const toForm = (c: AppVersionConfig): Form => ({
  latestVersion: c.latestVersion,
  latestBuildNumber: String(c.latestBuildNumber),
  minRequiredVersion: c.minRequiredVersion,
  minRequiredBuildNumber: String(c.minRequiredBuildNumber),
  forceUpdate: c.forceUpdate,
  updateUrl: c.updateUrl,
  title: c.title,
  message: c.message,
  releaseNotes: c.releaseNotes ?? "",
});

export default function AppVersionPage() {
  const [platform, setPlatform] = useState<Platform>("android");
  const query = useQuery({
    queryKey: ["app-config/version", platform],
    queryFn: () => api.get<{ data: AppVersionConfig }>("app-config/version", { platform }).then((r) => r.data),
  });

  return (
    <>
      <PageHeader title="App release" description="Which app versions doctors may use, and the update dialog older versions show." />
      <section className="overflow-hidden rounded-2xl border border-border bg-card">
        <StatusTabs<Platform>
          value={platform}
          onValueChange={setPlatform}
          items={[
            { value: "android", label: "Android" },
            { value: "ios", label: "iOS" },
          ]}
        />
      </section>
      {query.error ? (
        <ErrorState description={query.error.message} onRetry={() => void query.refetch()} />
      ) : !query.data ? (
        <Skeleton className="h-96 w-full rounded-2xl" />
      ) : (
        <ReleaseForm key={`${platform}:${query.data.updatedAt}`} platform={platform} config={query.data} />
      )}
    </>
  );
}

function ReleaseForm({ platform, config }: { platform: Platform; config: AppVersionConfig }) {
  const [initial] = useState(() => toForm(config));
  const [form, setForm] = useState(initial);
  const dirty = JSON.stringify(form) !== JSON.stringify(initial);
  const set = <K extends keyof Form>(key: K, value: Form[K]) => setForm((f) => ({ ...f, [key]: value }));

  const latestBuild = Number(form.latestBuildNumber);
  const minBuild = Number(form.minRequiredBuildNumber);
  const problems = [
    !form.latestVersion.trim() && "Latest version is required.",
    !form.minRequiredVersion.trim() && "Minimum version is required.",
    !(latestBuild >= 1) && "Latest build must be 1 or more.",
    !(minBuild >= 1) && "Minimum build must be 1 or more.",
    minBuild > latestBuild && "Minimum build can't be newer than the latest build.",
    !/^https?:\/\//.test(form.updateUrl.trim()) && "Store link must start with https://",
  ].filter(Boolean) as string[];

  const save = useAction(
    () =>
      api.post("app-config/version", {
        platform,
        latestVersion: form.latestVersion.trim(),
        latestBuildNumber: latestBuild,
        minRequiredVersion: form.minRequiredVersion.trim(),
        minRequiredBuildNumber: minBuild,
        forceUpdate: form.forceUpdate,
        updateUrl: form.updateUrl.trim(),
        title: form.title.trim(),
        message: form.message.trim(),
        releaseNotes: form.releaseNotes.trim(),
      }),
    { success: "Release policy saved", invalidate: [["app-config/version"], ["dashboard"]] },
  );

  return (
    <div className="grid gap-4 desk:gap-5 lg:grid-cols-5">
      <div className="flex flex-col gap-4 desk:gap-5 lg:col-span-3">
        <Panel title="Versions" icon={Smartphone} action={<span className="text-xs text-muted-foreground">Updated {formatDateTime(config.updatedAt)}</span>}>
          <FormGrid>
            <Field label="Latest version" required hint="Shown to users, e.g. 1.2.0">
              {(id) => <TextInput id={id} value={form.latestVersion} onValueChange={(v) => set("latestVersion", v)} />}
            </Field>
            <Field label="Latest build" required hint="versionCode in the store">
              {(id) => <NumberInput id={id} value={form.latestBuildNumber} onValueChange={(v) => set("latestBuildNumber", v.replace(/\D/g, ""))} />}
            </Field>
            <Field label="Minimum version" required hint="Older versions see the update dialog">
              {(id) => <TextInput id={id} value={form.minRequiredVersion} onValueChange={(v) => set("minRequiredVersion", v)} />}
            </Field>
            <Field label="Minimum build" required>
              {(id) => <NumberInput id={id} value={form.minRequiredBuildNumber} onValueChange={(v) => set("minRequiredBuildNumber", v.replace(/\D/g, ""))} />}
            </Field>
          </FormGrid>
          <div className="mt-4">
            <SwitchRow
              label="Force the update"
              description="On: users below the minimum build can't use the app until they update. Off: they can dismiss the dialog."
              checked={form.forceUpdate}
              onCheckedChange={(c) => set("forceUpdate", c)}
            />
          </div>
        </Panel>

        <Panel title="Update dialog" icon={ShieldAlert}>
          <FormGrid>
            <Field label="Store link" required className="sm:col-span-2">
              {(id) => <TextInput id={id} type="url" inputMode="url" value={form.updateUrl} onValueChange={(v) => set("updateUrl", v)} />}
            </Field>
            <Field label="Title" className="sm:col-span-2">
              {(id) => <TextInput id={id} value={form.title} onValueChange={(v) => set("title", v)} maxLength={190} />}
            </Field>
            <Field label="Message" className="sm:col-span-2">
              {(id) => <TextArea id={id} value={form.message} onValueChange={(v) => set("message", v)} maxLength={1000} />}
            </Field>
            <Field label="Release notes" className="sm:col-span-2">
              {(id) => <TextArea id={id} value={form.releaseNotes} onValueChange={(v) => set("releaseNotes", v)} />}
            </Field>
          </FormGrid>
        </Panel>

        {problems.length && dirty ? (
          <ul role="alert" className="flex flex-col gap-1 rounded-lg bg-danger-subtle px-3.5 py-2.5 text-table text-danger">
            {problems.map((p) => (
              <li key={p}>{p}</li>
            ))}
          </ul>
        ) : null}

        <div className="flex justify-end gap-2 phone:sticky phone:bottom-2 phone:z-10">
          <Button variant="ghost" disabled={!dirty || save.isPending} onClick={() => setForm(initial)}>
            Undo changes
          </Button>
          <Button disabled={!dirty || problems.length > 0 || save.isPending} onClick={() => save.mutate(undefined)}>
            Save release policy
          </Button>
        </div>
      </div>

      <div className="lg:col-span-2">
        <Panel title="What users see" icon={Smartphone} className="lg:sticky lg:top-0">
          <div className="mx-auto flex max-w-xs flex-col gap-3 rounded-3xl border border-border bg-surface-raised p-5 shadow-md">
            <div className="flex items-center justify-between gap-2">
              <span className="text-md font-semibold text-strong">{form.title || "App update"}</span>
              <Badge tone={form.forceUpdate ? "danger" : "info"}>{form.forceUpdate ? "Required" : "Optional"}</Badge>
            </div>
            <p className="text-table text-body">{form.message}</p>
            {form.releaseNotes ? <p className="rounded-lg bg-surface-sunken px-3 py-2 text-xs whitespace-pre-line text-muted-foreground">{form.releaseNotes}</p> : null}
            <span className="text-xs text-muted-foreground tabular-nums">
              v{form.latestVersion} (build {form.latestBuildNumber || "?"})
            </span>
            <div className="flex justify-end gap-2">
              {form.forceUpdate ? null : (
                <Button variant="ghost" size="sm" tabIndex={-1}>
                  Later
                </Button>
              )}
              <Button size="sm" tabIndex={-1}>
                <Download /> Update
              </Button>
            </div>
          </div>
          <p className="mt-3 text-center text-xs text-muted-foreground tabular-nums">Shown to builds below {form.minRequiredBuildNumber || "?"}.</p>
        </Panel>
      </div>
    </div>
  );
}
