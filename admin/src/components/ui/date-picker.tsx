"use client";

import * as React from "react";
import {
  CalendarIcon,
  ChevronDownIcon,
  ChevronLeftIcon,
  ChevronRightIcon,
  RotateCcwIcon,
} from "lucide-react";
import { PickerPopover, PickerTrigger } from "@/components/ui/picker";
import { cn } from "@/lib/utils";

const MONTH_NAMES = [
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December",
];

const SHORT_MONTH_NAMES = [
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec",
];

const DAYS_OF_WEEK = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"];

function parseIso(val?: string | null): Date | null {
  if (!val || !/^\d{4}-\d{2}-\d{2}$/.test(val)) return null;
  const [y, m, d] = val.split("-").map(Number);
  const date = new Date(y, m - 1, d);
  return isNaN(date.getTime()) ? null : date;
}

function toIso(d: Date): string {
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, "0");
  const day = String(d.getDate()).padStart(2, "0");
  return `${y}-${m}-${day}`;
}

function formatDisplay(isoVal?: string | null): string {
  const d = parseIso(isoVal);
  if (!d) return "";
  const day = d.getDate();
  const month = SHORT_MONTH_NAMES[d.getMonth()];
  const year = d.getFullYear();
  return `${day} ${month} ${year}`;
}

export interface DatePickerProps {
  id?: string;
  value: string | null | undefined;
  onValueChange: (value: string) => void;
  placeholder?: string;
  label?: string;
  size?: "sm" | "default" | "lg";
  clearable?: boolean;
  disabled?: boolean;
  invalid?: boolean;
  minDate?: string;
  maxDate?: string;
  className?: string;
}

export function DatePicker({
  id,
  value,
  onValueChange,
  placeholder = "Pick a date",
  label,
  size = "default",
  clearable = true,
  disabled,
  invalid,
  minDate,
  maxDate,
  className,
}: DatePickerProps) {
  const [open, setOpen] = React.useState(false);
  const selectedDate = React.useMemo(() => parseIso(value), [value]);

  // Current view state (year & month)
  const today = React.useMemo(() => new Date(), []);
  const [viewYear, setViewYear] = React.useState(
    () => selectedDate?.getFullYear() ?? today.getFullYear(),
  );
  const [viewMonth, setViewMonth] = React.useState(
    () => selectedDate?.getMonth() ?? today.getMonth(),
  );

  // View modes: 'calendar' | 'years' | 'months'
  const [viewMode, setViewMode] = React.useState<"calendar" | "years" | "months">(
    "calendar",
  );

  // Sync view when opened
  React.useEffect(() => {
    if (open) {
      if (selectedDate) {
        setViewYear(selectedDate.getFullYear());
        setViewMonth(selectedDate.getMonth());
      }
      setViewMode("calendar");
    }
  }, [open, selectedDate]);

  const minD = React.useMemo(() => parseIso(minDate), [minDate]);
  const maxD = React.useMemo(() => parseIso(maxDate), [maxDate]);

  const prevMonth = () => {
    if (viewMonth === 0) {
      setViewMonth(11);
      setViewYear((y) => y - 1);
    } else {
      setViewMonth((m) => m - 1);
    }
  };

  const nextMonth = () => {
    if (viewMonth === 11) {
      setViewMonth(0);
      setViewYear((y) => y + 1);
    } else {
      setViewMonth((m) => m + 1);
    }
  };

  const pickDate = (d: Date) => {
    onValueChange(toIso(d));
    setOpen(false);
  };

  const pickToday = () => {
    pickDate(new Date());
  };

  // Calendar cells generation
  const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate();
  const firstDayOfWeek = new Date(viewYear, viewMonth, 1).getDay(); // 0 is Sun

  const daysInPrevMonth = new Date(viewYear, viewMonth, 0).getDate();
  const prevMonthDays = Array.from(
    { length: firstDayOfWeek },
    (_, i) => daysInPrevMonth - firstDayOfWeek + i + 1,
  );

  const currentMonthDays = Array.from({ length: daysInMonth }, (_, i) => i + 1);

  const totalGridCount = 42; // 6 rows * 7
  const nextMonthDaysCount =
    totalGridCount - (prevMonthDays.length + currentMonthDays.length);
  const nextMonthDays = Array.from(
    { length: nextMonthDaysCount },
    (_, i) => i + 1,
  );

  // Quick years generator (100 years range around current year)
  const currentYear = today.getFullYear();
  const years = React.useMemo(() => {
    const list: number[] = [];
    for (let y = currentYear + 5; y >= currentYear - 100; y--) {
      list.push(y);
    }
    return list;
  }, [currentYear]);

  const yearsRef = React.useRef<HTMLDivElement>(null);

  React.useEffect(() => {
    if (viewMode === "years" && yearsRef.current) {
      const activeEl = yearsRef.current.querySelector<HTMLElement>(
        `[data-year="${viewYear}"]`,
      );
      if (activeEl) {
        activeEl.scrollIntoView({ block: "center" });
      }
    }
  }, [viewMode, viewYear]);

  return (
    <PickerPopover
      open={open}
      onOpenChange={setOpen}
      title={label ?? placeholder}
      className="w-80 p-3 select-none"
      trigger={
        <PickerTrigger
          id={id}
          size={size}
          icon={CalendarIcon}
          disabled={disabled}
          invalid={invalid}
          display={formatDisplay(value)}
          placeholder={placeholder}
          onClear={clearable && value ? () => onValueChange("") : undefined}
          className={className}
          trailing={
            <ChevronDownIcon className="ml-auto size-4 shrink-0 text-muted-foreground transition-transform group-aria-expanded/picker:rotate-180" />
          }
        />
      }
    >
      <div className="flex flex-col gap-2.5">
        {/* Navigation & Header */}
        <div className="flex items-center justify-between gap-1 border-b border-border pb-2.5">
          <div className="flex items-center gap-1">
            <button
              type="button"
              onClick={() =>
                setViewMode((m) => (m === "months" ? "calendar" : "months"))
              }
              className={cn(
                "rounded-md px-2 py-1 text-sm font-semibold transition hover:bg-surface-hover hover:text-strong",
                viewMode === "months" && "bg-surface-active text-primary",
              )}
            >
              {MONTH_NAMES[viewMonth]}
            </button>
            <button
              type="button"
              onClick={() =>
                setViewMode((m) => (m === "years" ? "calendar" : "years"))
              }
              className={cn(
                "rounded-md px-2 py-1 text-sm font-semibold transition hover:bg-surface-hover hover:text-strong",
                viewMode === "years" && "bg-surface-active text-primary",
              )}
            >
              {viewYear}
            </button>
          </div>

          <div className="flex items-center gap-0.5">
            <button
              type="button"
              aria-label="Previous month"
              onClick={prevMonth}
              className="flex size-7 items-center justify-center rounded-md text-muted-foreground transition hover:bg-surface-hover hover:text-strong active:scale-95"
            >
              <ChevronLeftIcon className="size-4" />
            </button>
            <button
              type="button"
              aria-label="Next month"
              onClick={nextMonth}
              className="flex size-7 items-center justify-center rounded-md text-muted-foreground transition hover:bg-surface-hover hover:text-strong active:scale-95"
            >
              <ChevronRightIcon className="size-4" />
            </button>
          </div>
        </div>

        {/* View Mode: Calendar Days */}
        {viewMode === "calendar" && (
          <div className="flex flex-col gap-1">
            {/* Weekday headers */}
            <div className="grid grid-cols-7 text-center">
              {DAYS_OF_WEEK.map((day) => (
                <span
                  key={day}
                  className="py-1 text-[0.75rem] font-medium text-muted-foreground"
                >
                  {day}
                </span>
              ))}
            </div>

            {/* Days Grid */}
            <div className="grid grid-cols-7 gap-1 text-center">
              {/* Prev Month Days */}
              {prevMonthDays.map((d) => (
                <button
                  key={`prev-${d}`}
                  type="button"
                  onClick={() => {
                    prevMonth();
                    pickDate(new Date(viewYear, viewMonth - 1, d));
                  }}
                  className="flex size-8 items-center justify-center rounded-md text-xs text-muted-foreground/40 transition hover:bg-surface-hover"
                >
                  {d}
                </button>
              ))}

              {/* Current Month Days */}
              {currentMonthDays.map((d) => {
                const cellDate = new Date(viewYear, viewMonth, d);
                const isSelected =
                  selectedDate &&
                  selectedDate.getFullYear() === viewYear &&
                  selectedDate.getMonth() === viewMonth &&
                  selectedDate.getDate() === d;

                const isToday =
                  today.getFullYear() === viewYear &&
                  today.getMonth() === viewMonth &&
                  today.getDate() === d;

                const isDisabled = Boolean(
                  (minD && cellDate < minD) || (maxD && cellDate > maxD),
                );

                return (
                  <button
                    key={`curr-${d}`}
                    type="button"
                    disabled={isDisabled}
                    onClick={() => pickDate(cellDate)}
                    className={cn(
                      "relative flex size-8 items-center justify-center rounded-lg text-xs font-medium transition",
                      "hover:not-disabled:bg-surface-hover hover:not-disabled:text-strong",
                      isSelected &&
                        "bg-primary! font-semibold text-primary-foreground! shadow-sm hover:bg-primary!",
                      !isSelected && isToday && "border border-primary text-primary",
                      isDisabled && "cursor-not-allowed opacity-25",
                    )}
                  >
                    {d}
                    {isToday && !isSelected && (
                      <span className="absolute bottom-1 size-1 rounded-full bg-primary" />
                    )}
                  </button>
                );
              })}

              {/* Next Month Days */}
              {nextMonthDays.map((d) => (
                <button
                  key={`next-${d}`}
                  type="button"
                  onClick={() => {
                    nextMonth();
                    pickDate(new Date(viewYear, viewMonth + 1, d));
                  }}
                  className="flex size-8 items-center justify-center rounded-md text-xs text-muted-foreground/40 transition hover:bg-surface-hover"
                >
                  {d}
                </button>
              ))}
            </div>
          </div>
        )}

        {/* View Mode: Month Picker */}
        {viewMode === "months" && (
          <div className="grid grid-cols-3 gap-1.5 py-1">
            {MONTH_NAMES.map((name, i) => {
              const isCurrent = viewMonth === i;
              return (
                <button
                  key={name}
                  type="button"
                  onClick={() => {
                    setViewMonth(i);
                    setViewMode("calendar");
                  }}
                  className={cn(
                    "flex h-9 items-center justify-center rounded-lg text-xs font-medium transition",
                    "hover:bg-surface-hover hover:text-strong",
                    isCurrent &&
                      "bg-primary text-primary-foreground font-semibold shadow-sm",
                  )}
                >
                  {SHORT_MONTH_NAMES[i]}
                </button>
              );
            })}
          </div>
        )}

        {/* View Mode: Year Picker with fast scroll */}
        {viewMode === "years" && (
          <div
            ref={yearsRef}
            className="grid max-h-56 grid-cols-4 gap-1.5 overflow-y-auto overscroll-contain py-1 pr-1"
          >
            {years.map((y) => {
              const isCurrent = viewYear === y;
              return (
                <button
                  key={y}
                  data-year={y}
                  type="button"
                  onClick={() => {
                    setViewYear(y);
                    setViewMode("calendar");
                  }}
                  className={cn(
                    "flex h-8 items-center justify-center rounded-lg text-xs font-medium tabular-nums transition",
                    "hover:bg-surface-hover hover:text-strong",
                    isCurrent &&
                      "bg-primary text-primary-foreground font-semibold shadow-sm",
                  )}
                >
                  {y}
                </button>
              );
            })}
          </div>
        )}

        {/* Footer Quick Actions */}
        <div className="flex items-center justify-between border-t border-border pt-2 text-xs">
          <button
            type="button"
            onClick={pickToday}
            className="flex items-center gap-1 rounded px-2 py-1 font-medium text-primary transition hover:bg-surface-hover"
          >
            <RotateCcwIcon className="size-3" />
            Today
          </button>

          {clearable && value && (
            <button
              type="button"
              onClick={() => {
                onValueChange("");
                setOpen(false);
              }}
              className="rounded px-2 py-1 font-medium text-muted-foreground transition hover:bg-surface-hover hover:text-danger"
            >
              Clear
            </button>
          )}
        </div>
      </div>
    </PickerPopover>
  );
}
