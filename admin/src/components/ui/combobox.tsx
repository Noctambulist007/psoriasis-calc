"use client";

import * as React from "react";
import { CheckIcon, ChevronDownIcon, SearchIcon } from "lucide-react";
import { PickerPopover, PickerTrigger } from "@/components/ui/picker";
import { cn } from "@/lib/utils";

export interface ComboboxOption<T extends string = string> {
  value: T;
  label: string;
  /** Muted second line: phone, code, unit… */
  description?: string;
  /** Extra search terms (Bangla name, slug). */
  keywords?: string;
  disabled?: boolean;
}

/**
 * The admin's select: a field that opens a list (popover on desktop, bottom sheet on a phone).
 * Lists longer than `searchFrom` get a search box that matches label, description and keywords.
 * Keyboard: ↑/↓ move, Home/End jump, Enter picks, typing filters, Esc closes.
 */
export function Combobox<T extends string>({
  id,
  value,
  onValueChange,
  options,
  placeholder = "Pick one",
  label,
  size = "default",
  searchFrom = 7,
  clearable = false,
  disabled,
  invalid,
  icon,
  className,
  emptyText = "Nothing matches",
}: {
  id?: string;
  value: T | "" | null | undefined;
  onValueChange: (value: T | "") => void;
  options: readonly ComboboxOption<T>[];
  placeholder?: string;
  /** Heading of the phone sheet. */
  label?: string;
  size?: "sm" | "default" | "lg";
  searchFrom?: number;
  clearable?: boolean;
  disabled?: boolean;
  invalid?: boolean;
  icon?: React.ComponentType<{ className?: string }>;
  className?: string;
  emptyText?: string;
}) {
  const [open, setOpen] = React.useState(false);
  const [query, setQuery] = React.useState("");
  const [active, setActive] = React.useState(0);
  const listRef = React.useRef<HTMLUListElement>(null);
  const searchable = options.length >= searchFrom;
  const selected = options.find((o) => o.value === value);

  const q = query.trim().toLowerCase();
  const shown = q ? options.filter((o) => `${o.label} ${o.description ?? ""} ${o.keywords ?? ""}`.toLowerCase().includes(q)) : options;

  const openWith = (next: boolean) => {
    setOpen(next);
    if (next) {
      setQuery("");
      setActive(Math.max(0, options.findIndex((o) => o.value === value)));
    }
  };

  // Keep the active row in view, and focus the list when there is no search box.
  React.useEffect(() => {
    if (!open) return;
    const frame = requestAnimationFrame(() => {
      if (!searchable) listRef.current?.focus({ preventScroll: true });
      listRef.current?.querySelector<HTMLElement>(`[data-index="${active}"]`)?.scrollIntoView({ block: "nearest" });
    });
    return () => cancelAnimationFrame(frame);
  }, [open, active, searchable]);

  const pick = (option: ComboboxOption<T> | undefined) => {
    if (!option || option.disabled) return;
    onValueChange(option.value);
    setOpen(false);
  };

  const onKeyDown = (e: React.KeyboardEvent) => {
    const last = shown.length - 1;
    if (e.key === "ArrowDown") setActive((i) => Math.min(last, i + 1));
    else if (e.key === "ArrowUp") setActive((i) => Math.max(0, i - 1));
    else if (e.key === "Home") setActive(0);
    else if (e.key === "End") setActive(last);
    else if (e.key === "Enter") pick(shown[active]);
    else return;
    e.preventDefault();
  };

  return (
    <PickerPopover
      open={open}
      onOpenChange={openWith}
      title={label ?? placeholder}
      className="w-(--anchor-width) min-w-56"
      trigger={
        <PickerTrigger
          id={id}
          size={size}
          icon={icon}
          disabled={disabled}
          invalid={invalid}
          display={selected?.label}
          placeholder={placeholder}
          onClear={clearable ? () => onValueChange("") : undefined}
          className={className}
          trailing={<ChevronDownIcon className="ml-auto shrink-0 text-muted-foreground transition-transform group-aria-expanded/picker:rotate-180" />}
        />
      }
    >
      {searchable ? (
        <div className="flex flex-none items-center gap-2 border-b border-border px-3 phone:mx-3 phone:mb-1 phone:rounded-lg phone:border phone:bg-card">
          <SearchIcon className="size-4 shrink-0 text-muted-foreground" />
          <input
            autoFocus
            value={query}
            onChange={(e) => {
              setQuery(e.target.value);
              setActive(0);
            }}
            onKeyDown={onKeyDown}
            placeholder="Search…"
            aria-label="Search options"
            className="h-10 min-w-0 flex-1 bg-transparent text-base text-strong outline-none placeholder:text-subtle md:text-control phone:h-11"
          />
        </div>
      ) : null}
      <ul
        ref={listRef}
        role="listbox"
        tabIndex={-1}
        aria-activedescendant={shown[active] ? `${id ?? "cb"}-opt-${active}` : undefined}
        onKeyDown={onKeyDown}
        className="min-h-0 overflow-y-auto overscroll-contain p-1 outline-none sm:max-h-72 phone:px-2"
      >
        {shown.length === 0 ? <li className="px-3 py-6 text-center text-table text-muted-foreground">{emptyText}</li> : null}
        {shown.map((o, i) => {
          const isSelected = o.value === value;
          return (
            <li
              key={o.value}
              id={`${id ?? "cb"}-opt-${i}`}
              data-index={i}
              role="option"
              aria-selected={isSelected}
              aria-disabled={o.disabled || undefined}
              onPointerMove={() => setActive(i)}
              onClick={() => pick(o)}
              className={cn(
                "flex min-h-9 cursor-pointer items-center gap-2.5 rounded-md px-2.5 py-1.5 text-control text-body phone:min-h-12 phone:rounded-xl phone:px-3 phone:text-kv",
                i === active && "bg-surface-hover text-strong",
                isSelected && "font-medium text-strong",
                o.disabled && "cursor-not-allowed opacity-40",
              )}
            >
              <span className="flex min-w-0 flex-1 flex-col">
                <span className="truncate">{o.label}</span>
                {o.description ? <span className="truncate text-xs font-normal text-muted-foreground">{o.description}</span> : null}
              </span>
              {isSelected ? <CheckIcon className="size-4 shrink-0 text-strong" /> : null}
            </li>
          );
        })}
      </ul>
    </PickerPopover>
  );
}
