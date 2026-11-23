import * as React from "react";
import type { LucideIcon } from "lucide-react";

import { Skeleton } from "@/components/ui/skeleton";
import { cn } from "@/lib/utils";

/**
 * The summary strip under a list's page header (prototype list "kpis"): one bordered card split
 * into equal cells, each with a tinted icon chip, a label and a large tabular value. A cell with
 * `onClick` is a button (prototype: clicking "Active" switches to the Active tab). Hidden under
 * 768px like the prototype, where the status tabs carry the same counts.
 */
export type StatCardTone = "neutral" | "success" | "warning" | "danger" | "muted";

export interface StatCardItem {
  id: string;
  label: React.ReactNode;
  /** Already formatted: "1,240", "1,11,40,62,500.00 Tk". `null` shows a skeleton. */
  value: React.ReactNode | null;
  icon: LucideIcon;
  /** Icon chip colour. neutral = ink, muted = grey. Default neutral. */
  tone?: StatCardTone;
  onClick?: () => void;
  /** Marks the cell matching the current status tab. */
  active?: boolean;
}

const DEFAULT_TONE: StatCardTone = "neutral";

const TONE_CLASS: Record<StatCardTone, string> = {
  neutral: "bg-primary/13 text-strong",
  success: "bg-success/13 text-success",
  warning: "bg-warning/13 text-warning",
  danger: "bg-danger/13 text-danger",
  muted: "bg-muted-foreground/13 text-body",
};

function StatCards({
  items,
  className,
  label,
}: {
  items: readonly StatCardItem[];
  className?: string;
  /** Accessible name of the group, e.g. "Party summary". */
  label?: string;
}) {
  if (items.length === 0) return null;
  return (
    <section
      data-slot="stat-cards"
      aria-label={label}
      className={cn(
        "hidden overflow-hidden rounded-2xl border border-border bg-card md:block",
        className,
      )}
    >
      <div className="-mr-px -mb-px grid grid-cols-[repeat(auto-fit,minmax(min(100%,230px),1fr))]">
        {items.map((item) => {
          const Icon = item.icon;
          const content = (
            <>
              <span className="flex min-w-0 items-center gap-2.5">
                <span
                  aria-hidden
                  className={cn(
                    "flex size-7 flex-none items-center justify-center rounded-lg",
                    TONE_CLASS[item.tone ?? DEFAULT_TONE],
                  )}
                >
                  <Icon className="size-3.75" />
                </span>
                <span className="truncate text-table text-muted-foreground">{item.label}</span>
              </span>
              {item.value === null ? (
                <Skeleton className="h-6 w-24" />
              ) : (
                <span className="text-lg leading-tight font-semibold tracking-tight wrap-anywhere text-strong tabular-nums xl:text-xl">
                  {item.value}
                </span>
              )}
            </>
          );
          const cell =
            "flex min-w-0 flex-col gap-3 px-5 py-4.5 text-left shadow-[inset_-1px_-1px_0_var(--border-subtle)] transition-colors duration-150";
          return item.onClick ? (
            <button
              key={item.id}
              type="button"
              onClick={item.onClick}
              aria-pressed={item.active}
              className={cn(
                cell,
                "cursor-pointer outline-none hover:bg-surface-hover focus-visible:shadow-[inset_0_0_0_2px_var(--border-focus)]",
              )}
            >
              {content}
            </button>
          ) : (
            <div key={item.id} className={cell}>
              {content}
            </div>
          );
        })}
      </div>
    </section>
  );
}

export { StatCards };
