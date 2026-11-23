"use client";

import * as React from "react";

import { Skeleton } from "@/components/ui/skeleton";
import { cn } from "@/lib/utils";

/**
 * Status tabs with counts across the top of a list card (prototype "All 1,240 · Active 853 ·
 * Archived 388"). Pass it to <DataTable statusTabs={…}>. Underlined tabs, 12.25px medium; the
 * count is a small grey chip that turns ink on the selected tab. Arrow keys move between tabs.
 */
export interface StatusTabItem<TValue extends string = string> {
  value: TValue;
  label: React.ReactNode;
  /** Formatted count. `undefined` hides the chip; `null` shows a loading chip. */
  count?: React.ReactNode | null;
}

function StatusTabs<TValue extends string>({
  items,
  value,
  onValueChange,
  label,
  className,
}: {
  items: readonly StatusTabItem<TValue>[];
  value: TValue;
  onValueChange: (value: TValue) => void;
  /** Accessible name, e.g. "Status". */
  label?: string;
  className?: string;
}) {
  const refs = React.useRef<(HTMLButtonElement | null)[]>([]);

  const onKeyDown = (event: React.KeyboardEvent, index: number) => {
    const step =
      event.key === "ArrowRight"
        ? 1
        : event.key === "ArrowLeft"
          ? -1
          : event.key === "Home"
            ? -index
            : event.key === "End"
              ? items.length - 1 - index
              : 0;
    if (step === 0) return;
    event.preventDefault();
    const next = (index + step + items.length) % items.length;
    const item = items[next];
    if (!item) return;
    refs.current[next]?.focus();
    onValueChange(item.value);
  };

  return (
    <div
      role="tablist"
      aria-label={label}
      data-slot="status-tabs"
      className={cn(
        "flex [scrollbar-width:none] gap-1 overflow-x-auto border-b border-border px-3",
        className,
      )}
    >
      {items.map((item, index) => {
        const selected = item.value === value;
        return (
          <button
            key={item.value}
            ref={(node) => {
              refs.current[index] = node;
            }}
            type="button"
            role="tab"
            aria-selected={selected}
            tabIndex={selected ? 0 : -1}
            onClick={() => onValueChange(item.value)}
            onKeyDown={(event) => onKeyDown(event, index)}
            className={cn(
              "-mb-px inline-flex items-center gap-2 border-b-2 border-transparent px-2.5 pt-3.5 pb-3 text-control font-medium whitespace-nowrap text-muted-foreground transition-colors outline-none hover:text-strong focus-visible:shadow-focus",
              selected && "border-primary text-primary",
            )}
          >
            {item.label}
            {item.count === undefined ? null : item.count === null ? (
              <Skeleton className="h-4 w-6 rounded-sm" />
            ) : (
              <span
                className={cn(
                  "rounded-sm px-1.5 py-px text-control-sm leading-normal font-semibold tabular-nums",
                  selected
                    ? "bg-primary-subtle text-primary"
                    : "bg-surface-sunken text-muted-foreground",
                )}
              >
                {item.count}
              </span>
            )}
          </button>
        );
      })}
    </div>
  );
}

export { StatusTabs };
