"use client";

import { useQuery } from "@tanstack/react-query";
import { ImageUp, Loader2, Plus, Trash2 } from "lucide-react";
import { useMemo, useRef, useState, type ReactNode } from "react";
import { Field, FormGrid, NumberInput, SelectInput, SwitchRow, TextArea, TextInput, type Option } from "@/components/shared/form";
import { ListCard, type Column } from "@/components/shared/list-card";
import { useAction } from "@/components/shared/misc";
import { Button } from "@/components/ui/button";
import { ConfirmDialog } from "@/components/ui/confirm-dialog";
import { PageHeader } from "@/components/ui/page-header";
import { SidePanel, SidePanelCancel, SidePanelFooter } from "@/components/ui/side-panel";
import { toast } from "@/components/ui/sonner";
import { StatCards, type StatCardItem } from "@/components/ui/stat-cards";
import { StatusTabs } from "@/components/ui/status-tabs";
import { api, assetUrl } from "@/lib/api";

export type FieldSpec = {
  key: string;
  label: string;
  required?: boolean;
  hint?: string;
  placeholder?: string;
  maxLength?: number;
  /** Full row in the form grid. */
  wide?: boolean;
  /** Only shown when creating. */
  createOnly?: boolean;
} & (
  | { type: "text" | "textarea" | "url" }
  | { type: "number"; unit?: string }
  | { type: "switch"; description?: string }
  | { type: "select"; options: Option[] }
  /** Image path with a preview; the file is uploaded to `upload` and its URL stored. */
  | { type: "image"; upload: string }
);

export type Row = { id: string };

/** Dynamic field access for the generic form (rows are typed interfaces without an index signature). */
const rec = (row: Row) => row as unknown as Record<string, unknown>;
export type Values = Record<string, string | boolean>;

export interface FilterTab<T> {
  value: string;
  label: string;
  match?: (row: T) => boolean;
}

const PAGE_SIZE = 25;

/**
 * A complete list + create/edit/delete screen for a simple record: filter tabs, search, a table
 * that becomes cards on a phone, and a side panel form. The API returns the whole (small) list, so
 * filtering, search and paging happen in the browser with no extra requests.
 */
export function MasterScreen<T extends Row>({
  title,
  description,
  noun,
  endpoint,
  columns,
  mobile,
  fields,
  searchPlaceholder,
  searchKeys,
  toPayload,
  fromRow,
  extraPanel,
  tabs,
  stats,
  panelTitle,
}: {
  title: string;
  description: string;
  /** "guide", "banner"… used in button and dialog copy. */
  noun: string;
  endpoint: string;
  columns: Column<T>[];
  mobile: (row: T) => ReactNode;
  fields: FieldSpec[];
  searchPlaceholder?: string;
  /** Fields matched by the search box. */
  searchKeys: (keyof T)[];
  /** Turns form strings into the DTO. Default: trims text, numbers for number fields, drops empty. */
  toPayload?: (values: Values, creating: boolean) => Record<string, unknown>;
  /** Turns a row into form values when the default (String(value)) isn't right. */
  fromRow?: (row: T) => Partial<Values>;
  /** Extra read-only content in the edit panel (preview…). */
  extraPanel?: (row: T) => ReactNode;
  /** Filter tabs; default All / Active / Inactive when rows have `isActive`. */
  tabs?: FilterTab<T>[];
  stats?: (rows: T[]) => StatCardItem[];
  panelTitle?: (row: T) => string;
}) {
  const [tab, setTab] = useState("all");
  const [search, setSearch] = useState("");
  const [page, setPage] = useState(1);
  const [editing, setEditing] = useState<T | "new" | null>(null);

  const query = useQuery({ queryKey: [endpoint], queryFn: () => api.get<T[]>(endpoint) });
  const all = query.data;

  const filterTabs = useMemo<FilterTab<T>[]>(
    () =>
      tabs ?? [
        { value: "all", label: "All" },
        { value: "active", label: "Active", match: (r) => rec(r).isActive !== false },
        { value: "inactive", label: "Inactive", match: (r) => rec(r).isActive === false },
      ],
    [tabs],
  );

  const filtered = useMemo(() => {
    if (!all) return undefined;
    const q = search.trim().toLowerCase();
    const current = filterTabs.find((t) => t.value === tab);
    return all.filter((r) => (!current?.match || current.match(r)) && (!q || searchKeys.some((k) => String(r[k] ?? "").toLowerCase().includes(q))));
  }, [all, search, tab, filterTabs, searchKeys]);

  const totalPages = filtered ? Math.max(1, Math.ceil(filtered.length / PAGE_SIZE)) : 1;
  const safePage = Math.min(page, totalPages);
  const rows = filtered?.slice((safePage - 1) * PAGE_SIZE, safePage * PAGE_SIZE);

  return (
    <>
      <PageHeader
        title={title}
        description={description}
        actions={
          <Button onClick={() => setEditing("new")}>
            <Plus /> New {noun}
          </Button>
        }
      />
      {stats ? <StatCards items={stats(all ?? []).map((s) => (all ? s : { ...s, value: null }))} /> : null}
      <ListCard
        tabs={
          filterTabs.length > 1 ? (
            <StatusTabs
              value={tab}
              onValueChange={(v) => {
                setTab(v);
                setPage(1);
              }}
              items={filterTabs.map((t) => ({ value: t.value, label: t.label, count: all ? (t.match ? all.filter(t.match).length : all.length) : undefined }))}
            />
          ) : undefined
        }
        search={search}
        onSearch={(v) => {
          setSearch(v);
          setPage(1);
        }}
        searchPlaceholder={searchPlaceholder ?? `Search ${title.toLowerCase()}`}
        onRefresh={() => void query.refetch()}
        refreshing={query.isFetching}
        columns={columns}
        rows={rows}
        rowKey={(r) => r.id}
        onRowClick={(r) => setEditing(r)}
        mobile={mobile}
        loading={query.isLoading}
        error={query.error}
        onRetry={() => void query.refetch()}
        page={safePage}
        totalPages={totalPages}
        total={filtered?.length}
        onPage={setPage}
      />
      {editing ? (
        <MasterPanel<T>
          key={editing === "new" ? "new" : editing.id}
          row={editing === "new" ? null : editing}
          noun={noun}
          endpoint={endpoint}
          fields={fields}
          toPayload={toPayload}
          fromRow={fromRow}
          title={editing !== "new" && panelTitle ? panelTitle(editing) : undefined}
          extra={editing !== "new" && extraPanel ? extraPanel(editing) : null}
          onClose={() => setEditing(null)}
        />
      ) : null}
    </>
  );
}

function initialValues<T extends Row>(fields: FieldSpec[], row: T | null, fromRow?: (row: T) => Partial<Values>): Values {
  const v: Values = {};
  for (const f of fields) {
    const raw = row ? rec(row)[f.key] : undefined;
    if (f.type === "switch") v[f.key] = row ? raw !== false : true;
    else v[f.key] = raw === null || raw === undefined ? "" : String(raw);
  }
  if (row && fromRow) Object.assign(v, fromRow(row));
  return v;
}

export function defaultPayload(fields: FieldSpec[], values: Values, creating: boolean) {
  const out: Record<string, unknown> = {};
  for (const f of fields) {
    if (f.createOnly && !creating) continue;
    const v = values[f.key];
    if (f.type === "switch") out[f.key] = v;
    else if (typeof v === "string") {
      const t = v.trim();
      if (t === "") {
        // On edit, an emptied optional text field is cleared; otherwise left out.
        if (!creating && (f.type === "text" || f.type === "textarea" || f.type === "url")) out[f.key] = "";
        continue;
      }
      out[f.key] = f.type === "number" ? Number(t) : t;
    }
  }
  return out;
}

function MasterPanel<T extends Row>({
  row,
  noun,
  endpoint,
  fields,
  toPayload,
  fromRow,
  title,
  extra,
  onClose,
}: {
  row: T | null;
  noun: string;
  endpoint: string;
  fields: FieldSpec[];
  toPayload?: (values: Values, creating: boolean) => Record<string, unknown>;
  fromRow?: (row: T) => Partial<Values>;
  title?: string;
  extra: ReactNode;
  onClose: () => void;
}) {
  const creating = row === null;
  const [values, setValues] = useState<Values>(() => initialValues(fields, row, fromRow));
  const [initial] = useState(values);
  const [touched, setTouched] = useState(false);
  const [confirmDelete, setConfirmDelete] = useState(false);
  const dirty = JSON.stringify(values) !== JSON.stringify(initial);
  const set = (key: string, value: string | boolean) => setValues((v) => ({ ...v, [key]: value }));

  const payload = () => (toPayload ? toPayload(values, creating) : defaultPayload(fields, values, creating));
  const save = useAction(() => (creating ? api.post(endpoint, payload()) : api.patch(`${endpoint}/${row!.id}`, payload())), {
    success: creating ? `${capitalize(noun)} added` : "Changes saved",
    invalidate: [[endpoint], ["dashboard"]],
    onSuccess: onClose,
  });
  const remove = useAction(() => api.del(`${endpoint}/${row!.id}`), {
    success: `${capitalize(noun)} deleted`,
    invalidate: [[endpoint], ["dashboard"]],
    onSuccess: onClose,
  });

  const missing = fields.filter((f) => f.required && (!f.createOnly || creating) && f.type !== "switch" && !String(values[f.key] ?? "").trim());
  const submit = () => {
    setTouched(true);
    if (missing.length === 0) save.mutate(undefined);
  };

  const visible = fields.filter((f) => !f.createOnly || creating);
  const switches = visible.filter((f) => f.type === "switch");
  const inputs = visible.filter((f) => f.type !== "switch");

  return (
    <SidePanel
      open
      onOpenChange={(open) => !open && onClose()}
      size="md"
      title={creating ? `New ${noun}` : (title ?? String((row && (rec(row).title ?? rec(row).name ?? rec(row).code)) ?? capitalize(noun)))}
      subtitle={creating ? undefined : `Edit ${noun}`}
      dirty={dirty && !save.isSuccess}
      footer={
        <SidePanelFooter
          start={
            !creating ? (
              <Button variant="ghost" className="text-danger hover:text-danger" onClick={() => setConfirmDelete(true)}>
                <Trash2 /> Delete
              </Button>
            ) : null
          }
        >
          <SidePanelCancel>Cancel</SidePanelCancel>
          <Button onClick={submit} disabled={save.isPending || (!creating && !dirty)}>
            {creating ? `Add ${noun}` : "Save"}
          </Button>
        </SidePanelFooter>
      }
    >
      <div className="flex flex-col gap-4">
        <FormGrid>
          {inputs.map((f) => (
            <Field
              key={f.key}
              label={f.label}
              required={f.required}
              hint={f.hint}
              error={touched && missing.includes(f) ? `${f.label} is required.` : null}
              className={f.wide || f.type === "textarea" || f.type === "image" ? "sm:col-span-2" : undefined}
            >
              {(id) =>
                f.type === "textarea" ? (
                  <TextArea id={id} value={String(values[f.key])} onValueChange={(v) => set(f.key, v)} placeholder={f.placeholder} maxLength={f.maxLength} />
                ) : f.type === "number" ? (
                  <NumberInput id={id} value={String(values[f.key])} onValueChange={(v) => set(f.key, v)} unit={f.unit} placeholder={f.placeholder} />
                ) : f.type === "select" ? (
                  <SelectInput id={id} label={f.label} value={String(values[f.key])} onValueChange={(v) => set(f.key, v)} options={f.options} />
                ) : f.type === "image" ? (
                  <ImageField id={id} value={String(values[f.key])} onValueChange={(v) => set(f.key, v)} upload={f.upload} />
                ) : (
                  <TextInput
                    id={id}
                    type={f.type === "url" ? "url" : "text"}
                    inputMode={f.type === "url" ? "url" : undefined}
                    value={String(values[f.key])}
                    onValueChange={(v) => set(f.key, v)}
                    placeholder={f.placeholder}
                    maxLength={f.maxLength}
                  />
                )
              }
            </Field>
          ))}
        </FormGrid>
        {switches.map((f) => (
          <SwitchRow key={f.key} label={f.label} description={f.type === "switch" ? f.description : undefined} checked={values[f.key] === true} onCheckedChange={(c) => set(f.key, c)} />
        ))}
      </div>
      {extra}
      <ConfirmDialog
        open={confirmDelete}
        onOpenChange={setConfirmDelete}
        title={`Delete this ${noun}?`}
        description="This can't be undone. The mobile app stops showing it straight away."
        confirmLabel="Delete"
        variant="destructive"
        onConfirm={() => remove.mutateAsync(undefined)}
      />
    </SidePanel>
  );
}

/** Image path field: preview, upload (max 5 MB, images only — enforced by the API too) or paste a URL. */
function ImageField({ id, value, onValueChange, upload }: { id: string; value: string; onValueChange: (v: string) => void; upload: string }) {
  const input = useRef<HTMLInputElement>(null);
  const [uploading, setUploading] = useState(false);

  const pick = async (file: File | undefined) => {
    if (!file) return;
    if (file.size > 5 * 1024 * 1024) {
      toast.error("Images must be 5 MB or smaller.");
      return;
    }
    setUploading(true);
    try {
      const res = await api.upload<{ imageUrl: string }>(upload, file);
      onValueChange(res.imageUrl);
      toast.success("Image uploaded");
    } catch (err) {
      toast.error((err as Error).message);
    } finally {
      setUploading(false);
      if (input.current) input.current.value = "";
    }
  };

  return (
    <div className="flex flex-col gap-2.5">
      <div className="flex items-center gap-3">
        <div className="flex size-20 shrink-0 items-center justify-center overflow-hidden rounded-lg border border-border bg-surface-sunken">
          {value ? (
            // eslint-disable-next-line @next/next/no-img-element
            <img src={assetUrl(value)} alt="" loading="lazy" decoding="async" className="size-full object-cover" />
          ) : (
            <ImageUp className="size-5 text-subtle" aria-hidden />
          )}
        </div>
        <div className="flex min-w-0 flex-1 flex-col gap-2">
          <input ref={input} type="file" accept="image/jpeg,image/png,image/webp,image/gif" className="hidden" onChange={(e) => void pick(e.target.files?.[0])} />
          <Button type="button" variant="outline" size="sm" disabled={uploading} onClick={() => input.current?.click()} className="self-start">
            {uploading ? <Loader2 className="animate-spin" /> : <ImageUp />} {value ? "Replace image" : "Upload image"}
          </Button>
          <span className="text-xs text-muted-foreground">JPEG, PNG, WebP or GIF, up to 5 MB.</span>
        </div>
      </div>
      <TextInput id={id} value={value} onValueChange={onValueChange} placeholder="/res/assets/uploads/… or https://…" />
    </div>
  );
}

/** Small image cell for tables and phone rows. */
export function Thumb({ src, className }: { src: string | null | undefined; className?: string }) {
  return (
    <span className={`flex size-10 shrink-0 items-center justify-center overflow-hidden rounded-md border border-border bg-surface-sunken ${className ?? ""}`}>
      {src ? (
        // eslint-disable-next-line @next/next/no-img-element
        <img src={assetUrl(src)} alt="" loading="lazy" decoding="async" className="size-full object-cover" />
      ) : null}
    </span>
  );
}

const capitalize = (s: string) => s.charAt(0).toUpperCase() + s.slice(1);
