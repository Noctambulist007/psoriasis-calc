"use client";

import { ChevronLeft, ChevronRight, RefreshCw, Search, X } from "lucide-react";
import { useEffect, useState, type ReactNode } from "react";
import { Button } from "@/components/ui/button";
import { EmptyState } from "@/components/ui/empty-state";
import { ErrorState } from "@/components/ui/error-state";
import { Skeleton } from "@/components/ui/skeleton";
import { formatNumber } from "@/lib/format";
import { cn } from "@/lib/utils";

export interface Column<T> {
  key: string;
  header: ReactNode;
  cell: (row: T, index: number) => ReactNode;
  align?: "left" | "right" | "center";
  /** Hide on smaller desktops to keep the table readable. */
  className?: string;
}

/**
 * The reference's list card: optional status tabs across the top, a toolbar (search, filters,
 * refresh), the table, then the pager. On a phone the rows become cards with a pressed state:
 * `mobile` renders each card's content.
 */
export function ListCard<T>({
  tabs,
  search,
  onSearch,
  searchPlaceholder = "Search",
  filters,
  actions,
  columns,
  rows,
  rowKey,
  onRowClick,
  mobile,
  loading,
  error,
  onRetry,
  onRefresh,
  refreshing,
  empty,
  page,
  totalPages,
  total,
  onPage,
  footer,
  className,
}: {
  tabs?: ReactNode;
  search?: string;
  onSearch?: (value: string) => void;
  searchPlaceholder?: string;
  filters?: ReactNode;
  actions?: ReactNode;
  columns: Column<T>[];
  rows: T[] | undefined;
  rowKey: (row: T) => string;
  onRowClick?: (row: T) => void;
  mobile: (row: T) => ReactNode;
  loading?: boolean;
  error?: Error | null;
  onRetry?: () => void;
  onRefresh?: () => void;
  refreshing?: boolean;
  empty?: ReactNode;
  page?: number;
  totalPages?: number;
  total?: number;
  onPage?: (page: number) => void;
  footer?: ReactNode;
  className?: string;
}) {
  const hasToolbar = onSearch || filters || actions || onRefresh;
  return (
    <section className={cn("flex min-w-0 flex-col overflow-hidden rounded-2xl border border-border bg-card phone:-mx-4 phone:rounded-none phone:border-x-0", className)}>
      {tabs}
      {hasToolbar ? (
        <div className="flex flex-wrap items-center gap-2 border-b border-border px-4 py-3 phone:px-4">
          {onSearch ? <SearchBox value={search ?? ""} onChange={onSearch} placeholder={searchPlaceholder} /> : null}
          {filters}
          <div className="ml-auto flex items-center gap-1.5">
            {actions}
            {onRefresh ? (
              <Button variant="ghost" size="icon-sm" aria-label="Refresh" onClick={onRefresh} className="phone:hidden">
                <RefreshCw className={cn("size-4", refreshing && "animate-spin")} />
              </Button>
            ) : null}
          </div>
        </div>
      ) : null}

      {error ? (
        <ErrorState description={error.message} onRetry={onRetry} />
      ) : loading || !rows ? (
        <LoadingRows />
      ) : rows.length === 0 ? (
        (empty ?? <EmptyState title="No records match" description="Try another search or filter." />)
      ) : (
        <>
          {/* Desktop and tablet: the table */}
          <div className="scrollbar-thin overflow-x-auto phone:hidden">
            <table className="w-full border-collapse text-table">
              <thead>
                <tr className="bg-surface-sunken/60">
                  {columns.map((c) => (
                    <th
                      key={c.key}
                      scope="col"
                      className={cn(
                        "h-10 px-4 text-left text-table-head font-medium whitespace-nowrap text-muted-foreground first:pl-5 last:pr-5",
                        c.align === "right" && "text-right",
                        c.align === "center" && "text-center",
                        c.className,
                      )}
                    >
                      {c.header}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {rows.map((row, i) => (
                  <tr
                    key={rowKey(row)}
                    onClick={onRowClick ? () => onRowClick(row) : undefined}
                    onKeyDown={
                      onRowClick
                        ? (e) => {
                            if (e.key === "Enter") onRowClick(row);
                          }
                        : undefined
                    }
                    tabIndex={onRowClick ? 0 : undefined}
                    className={cn(
                      "border-t border-border text-body transition-colors",
                      onRowClick && "cursor-pointer outline-none hover:bg-surface-hover focus-visible:bg-surface-hover",
                    )}
                  >
                    {columns.map((c) => (
                      <td
                        key={c.key}
                        className={cn(
                          "h-12 px-4 py-2 align-middle first:pl-5 last:pr-5",
                          c.align === "right" && "text-right tabular-nums",
                          c.align === "center" && "text-center",
                          c.className,
                        )}
                      >
                        {c.cell(row, i)}
                      </td>
                    ))}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Phone: card rows */}
          <ul className="hidden flex-col phone:flex">
            {rows.map((row) => (
              <li key={rowKey(row)} className="border-t border-border first:border-t-0">
                {onRowClick ? (
                  <button type="button" onClick={() => onRowClick(row)} className="flex w-full flex-col gap-1.5 px-4 py-3.5 text-left outline-none active:bg-surface-active">
                    {mobile(row)}
                  </button>
                ) : (
                  <div className="flex flex-col gap-1.5 px-4 py-3.5">{mobile(row)}</div>
                )}
              </li>
            ))}
          </ul>
        </>
      )}

      {footer}
      {onPage && totalPages && totalPages > 1 ? <Pager page={page ?? 1} totalPages={totalPages} total={total} onPage={onPage} /> : null}
    </section>
  );
}

function LoadingRows() {
  return (
    <div className="flex flex-col" aria-busy role="status" aria-label="Loading">
      {Array.from({ length: 6 }, (_, i) => (
        <div key={i} className="flex items-center gap-4 border-t border-border px-5 py-3.5 first:border-t-0">
          <Skeleton className="h-4 w-28" />
          <Skeleton className="h-4 flex-1" />
          <Skeleton className="h-4 w-20" />
        </div>
      ))}
    </div>
  );
}

export function Pager({ page, totalPages, total, onPage }: { page: number; totalPages: number; total?: number; onPage: (page: number) => void }) {
  return (
    <div className="flex items-center justify-between gap-2 border-t border-border px-4 py-2.5 text-table text-muted-foreground">
      <span className="tabular-nums">
        Page {page} of {totalPages}
        {total !== undefined ? ` · ${formatNumber(total)} records` : ""}
      </span>
      <div className="flex items-center gap-1">
        <Button variant="outline" size="icon-sm" aria-label="Previous page" disabled={page <= 1} onClick={() => onPage(page - 1)}>
          <ChevronLeft />
        </Button>
        <Button variant="outline" size="icon-sm" aria-label="Next page" disabled={page >= totalPages} onClick={() => onPage(page + 1)}>
          <ChevronRight />
        </Button>
      </div>
    </div>
  );
}

/** Search field that reports after typing pauses (300ms). */
export function SearchBox({ value, onChange, placeholder, className }: { value: string; onChange: (value: string) => void; placeholder?: string; className?: string }) {
  const [text, setText] = useState(value);
  useEffect(() => {
    // Follow outside resets (e.g. "Clear filters").
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setText(value);
  }, [value]);
  useEffect(() => {
    if (text === value) return;
    const t = setTimeout(() => onChange(text), 300);
    return () => clearTimeout(t);
  }, [text, value, onChange]);

  return (
    <div className={cn("relative w-full sm:w-72", className)}>
      <Search className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground" aria-hidden />
      <input
        type="search"
        value={text}
        onChange={(e) => setText(e.target.value)}
        placeholder={placeholder}
        aria-label={placeholder}
        className="h-control-md w-full rounded-md border border-transparent bg-surface-sunken pr-8 pl-9 text-base text-strong outline-none placeholder:text-subtle focus-visible:border-ring focus-visible:bg-card focus-visible:shadow-focus sm:h-control-sm sm:text-control [&::-webkit-search-cancel-button]:hidden"
      />
      {text ? (
        <button
          type="button"
          aria-label="Clear search"
          onClick={() => {
            setText("");
            onChange("");
          }}
          className="absolute top-1/2 right-2 flex size-5 -translate-y-1/2 items-center justify-center rounded-sm text-muted-foreground hover:text-strong"
        >
          <X className="size-3.5" />
        </button>
      ) : null}
    </div>
  );
}

/** Two-line cell: name over a muted code/phone, like the reference's party list. */
export function TwoLine({ primary, secondary, className }: { primary: ReactNode; secondary?: ReactNode; className?: string }) {
  return (
    <div className={cn("flex min-w-0 flex-col", className)}>
      <span className="truncate font-medium text-strong">{primary}</span>
      {secondary ? <span className="truncate text-xs text-muted-foreground tabular-nums">{secondary}</span> : null}
    </div>
  );
}

/** A card row on a phone: title + trailing value on top, muted meta and badges under it. */
export function MobileRow({ title, trailing, meta, badges }: { title: ReactNode; trailing?: ReactNode; meta?: ReactNode; badges?: ReactNode }) {
  return (
    <>
      <div className="flex items-start justify-between gap-3">
        <span className="min-w-0 truncate text-kv font-medium text-strong">{title}</span>
        {trailing ? <span className="shrink-0 text-kv font-semibold text-strong tabular-nums">{trailing}</span> : null}
      </div>
      {meta ? <div className="truncate text-xs text-muted-foreground tabular-nums">{meta}</div> : null}
      {badges ? <div className="flex flex-wrap items-center gap-1.5">{badges}</div> : null}
    </>
  );
}
