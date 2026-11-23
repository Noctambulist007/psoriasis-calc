"use client";

import { useMutation, useQueryClient, type QueryKey } from "@tanstack/react-query";
import type { LucideIcon } from "lucide-react";
import type { ReactNode } from "react";
import { toast } from "@/components/ui/sonner";
import { StatusBadge, type StatusTone } from "@/components/ui/status-badge";
import { cn } from "@/lib/utils";


export function Badge({ tone, children, dot = true }: { tone: StatusTone; children: ReactNode; dot?: boolean }) {
  return (
    <StatusBadge tone={tone} dot={dot}>
      {children}
    </StatusBadge>
  );
}

export function ActiveBadge({ active }: { active: boolean }) {
  return <Badge tone={active ? "success" : "neutral"}>{active ? "Active" : "Inactive"}</Badge>;
}

/** A bordered card with a heading row (title, optional icon chip and action) and a body. */
export function Panel({
  title,
  icon: Icon,
  action,
  children,
  className,
  bodyClassName,
}: {
  title?: ReactNode;
  icon?: LucideIcon;
  action?: ReactNode;
  children: ReactNode;
  className?: string;
  bodyClassName?: string;
}) {
  return (
    <section className={cn("flex min-w-0 flex-col overflow-hidden rounded-2xl border border-border bg-card", className)}>
      {title ? (
        <div className="flex min-h-14 items-center justify-between gap-3 border-b border-border px-5 py-3">
          <h2 className="flex min-w-0 items-center gap-2.5 text-md font-semibold text-strong">
            {Icon ? (
              <span aria-hidden className="flex size-7 flex-none items-center justify-center rounded-lg border border-border text-strong">
                <Icon className="size-3.75" />
              </span>
            ) : null}
            <span className="truncate">{title}</span>
          </h2>
          {action}
        </div>
      ) : null}
      <div className={cn("p-5", bodyClassName)}>{children}</div>
    </section>
  );
}

/** Key/value rows (the side panel's view mode). */
export function KeyValue({ items, className }: { items: { label: ReactNode; value: ReactNode; hidden?: boolean }[]; className?: string }) {
  return (
    <dl className={cn("grid grid-cols-[minmax(7rem,auto)_1fr] gap-x-4 gap-y-2.5 text-kv", className)}>
      {items
        .filter((i) => !i.hidden)
        .map((item, i) => (
          <div key={i} className="contents">
            <dt className="text-muted-foreground">{item.label}</dt>
            <dd className="min-w-0 text-right break-words text-strong sm:text-left">{item.value ?? "—"}</dd>
          </div>
        ))}
    </dl>
  );
}

/** Uppercase section label inside panels and forms. */
export function SectionLabel({ children, className }: { children: ReactNode; className?: string }) {
  return <h3 className={cn("text-2xs font-semibold tracking-wider text-muted-foreground uppercase", className)}>{children}</h3>;
}


/**
 * A mutation that toasts on success, shows the API's message on failure and refreshes the given
 * queries. Returns the react-query mutation.
 */
export function useAction<TVars, TResult = unknown>(
  fn: (vars: TVars) => Promise<TResult>,
  opts: { success?: string | ((result: TResult) => string); invalidate?: QueryKey[]; onSuccess?: (result: TResult) => void } = {},
) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: fn,
    onSuccess: async (result) => {
      if (opts.success) toast.success(typeof opts.success === "function" ? opts.success(result) : opts.success);
      await Promise.all((opts.invalidate ?? []).map((key) => queryClient.invalidateQueries({ queryKey: key })));
      opts.onSuccess?.(result);
    },
    onError: (error: Error) => {
      toast.error(error.message);
    },
  });
}


/** Horizontal share bars (breakdowns by service, category, method). */
export function ShareList({ items, format }: { items: { label: string; value: number; meta?: string }[]; format: (v: number) => string }) {
  const max = Math.max(1, ...items.map((i) => i.value));
  if (items.length === 0) return <p className="py-4 text-center text-table text-muted-foreground">Nothing in this period.</p>;
  return (
    <ul className="flex flex-col gap-3">
      {items.map((item) => (
        <li key={item.label} className="flex flex-col gap-1.5">
          <div className="flex items-baseline justify-between gap-3 text-table">
            <span className="truncate text-strong">{item.label}</span>
            <span className="shrink-0 text-body tabular-nums">
              {item.meta ? <span className="mr-2 text-muted-foreground">{item.meta}</span> : null}
              {format(item.value)}
            </span>
          </div>
          <div className="h-1.5 overflow-hidden rounded-pill bg-surface-sunken">
            <div className="h-full rounded-pill bg-chart-ink" style={{ width: `${(item.value / max) * 100}%` }} />
          </div>
        </li>
      ))}
    </ul>
  );
}


