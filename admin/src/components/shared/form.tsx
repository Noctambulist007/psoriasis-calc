"use client";

import { useId, type ReactNode } from "react";
import { Input } from "@/components/ui/input";
import { Combobox } from "@/components/ui/combobox";
import { DatePicker, type DatePickerProps } from "@/components/ui/date-picker";
import { Switch } from "@/components/ui/switch";
import { Textarea } from "@/components/ui/textarea";
import { cn } from "@/lib/utils";

/**
 * Form building blocks matching the reference's side-panel forms: label on top (with a red * when
 * required), the control, then a muted hint or the error in red.
 */
export function Field({
  label,
  required,
  hint,
  error,
  className,
  children,
}: {
  label: ReactNode;
  required?: boolean;
  hint?: ReactNode;
  error?: string | null;
  className?: string;
  children: (id: string) => ReactNode;
}) {
  const id = useId();
  return (
    <div className={cn("flex min-w-0 flex-col gap-1.5", className)}>
      <label htmlFor={id} className="text-control font-medium text-strong">
        {label}
        {required ? (
          <span aria-hidden className="ml-0.5 text-danger">
            *
          </span>
        ) : null}
      </label>
      {children(id)}
      {error ? (
        <span className="text-xs text-danger">{error}</span>
      ) : hint ? (
        <span className="text-xs text-muted-foreground">{hint}</span>
      ) : null}
    </div>
  );
}

/** Two columns from tablet width up, one on a phone. `cols={3}` for short fields. */
export function FormGrid({ cols = 2, className, children }: { cols?: 1 | 2 | 3; className?: string; children: ReactNode }) {
  return (
    <div
      className={cn(
        "grid grid-cols-1 gap-x-4 gap-y-4",
        cols === 2 && "sm:grid-cols-2",
        cols === 3 && "sm:grid-cols-3",
        className,
      )}
    >
      {children}
    </div>
  );
}

type InputProps = Omit<React.ComponentProps<"input">, "onChange" | "value"> & {
  value: string | number | null | undefined;
  onValueChange: (value: string) => void;
};

export function TextInput({ value, onValueChange, className, ...props }: InputProps) {
  return <Input value={value ?? ""} onChange={(e) => onValueChange(e.target.value)} className={cn("w-full", className)} {...props} />;
}

/** Right-aligned tabular number with a unit ("Tk", "kg") inside the field. */
export function NumberInput({
  value,
  onValueChange,
  unit,
  className,
  ...props
}: InputProps & { unit?: string }) {
  return (
    <div className={cn("relative", className)}>
      <Input
        inputMode="decimal"
        value={value ?? ""}
        onChange={(e) => onValueChange(e.target.value.replace(/[^\d.]/g, ""))}
        className={cn("w-full text-right tabular-nums", unit && "pr-10")}
        {...props}
      />
      {unit ? <span className="pointer-events-none absolute inset-y-0 right-3 flex items-center text-control text-muted-foreground">{unit}</span> : null}
    </div>
  );
}

export function TextArea({
  value,
  onValueChange,
  ...props
}: Omit<React.ComponentProps<"textarea">, "onChange" | "value"> & { value: string | null | undefined; onValueChange: (value: string) => void }) {
  return <Textarea value={value ?? ""} onChange={(e) => onValueChange(e.target.value)} {...props} />;
}

export interface Option<T extends string = string> {
  value: T;
  label: string;
  /** Muted second line in the list. */
  description?: string;
  /** Extra search terms (Bangla, codes). */
  keywords?: string;
}

/**
 * The admin's dropdown (Combobox): a list in a popover, a bottom sheet on a phone, with search once
 * the list is long. `placeholder` shows while nothing is picked; `clearable` adds an ×.
 */
export function SelectInput<T extends string>({
  id,
  value,
  onValueChange,
  options,
  placeholder = "Pick one",
  label,
  size = "default",
  className,
  disabled,
  clearable,
  invalid,
}: {
  id?: string;
  value: T | "" | null | undefined;
  onValueChange: (value: T) => void;
  options: readonly Option<T>[];
  placeholder?: string;
  /** Heading of the phone sheet; defaults to the placeholder. */
  label?: string;
  size?: "sm" | "default" | "lg";
  className?: string;
  disabled?: boolean;
  clearable?: boolean;
  invalid?: boolean;
}) {
  return (
    <Combobox<T>
      id={id}
      value={value}
      onValueChange={(v) => onValueChange(v as T)}
      options={options}
      placeholder={placeholder}
      label={label}
      size={size}
      clearable={clearable}
      disabled={disabled}
      invalid={invalid}
      className={cn(size !== "sm" && "w-full", className)}
    />
  );
}

/**
 * The admin's custom date picker: formatted trigger with calendar icon, month/year jumper,
 * days grid, today highlight, and quick today/clear actions.
 */
export function DateInput({
  id,
  value,
  onValueChange,
  placeholder = "Pick a date",
  label,
  size = "default",
  className,
  disabled,
  clearable = true,
  invalid,
  minDate,
  maxDate,
}: DatePickerProps) {
  return (
    <DatePicker
      id={id}
      value={value}
      onValueChange={onValueChange}
      placeholder={placeholder}
      label={label}
      size={size}
      disabled={disabled}
      clearable={clearable}
      invalid={invalid}
      minDate={minDate}
      maxDate={maxDate}
      className={cn(size !== "sm" && "w-full", className)}
    />
  );
}

export { DatePicker };

/** A switch with its label and a one-line explanation, as a bordered row. */
export function SwitchRow({
  label,
  description,
  checked,
  onCheckedChange,
}: {
  label: ReactNode;
  description?: ReactNode;
  checked: boolean;
  onCheckedChange: (checked: boolean) => void;
}) {
  const id = useId();
  return (
    <div className="flex items-center justify-between gap-4 rounded-lg border border-border px-3.5 py-3">
      <label htmlFor={id} className="flex min-w-0 flex-col gap-0.5">
        <span className="text-control font-medium text-strong">{label}</span>
        {description ? <span className="text-xs text-muted-foreground">{description}</span> : null}
      </label>
      <Switch id={id} checked={checked} onCheckedChange={onCheckedChange} />
    </div>
  );
}

/** `""` → undefined and numeric strings → numbers, for optional numeric DTO fields. */
export const num = (v: string | number | null | undefined) => (v === "" || v === null || v === undefined ? undefined : Number(v));
export const str = (v: string | null | undefined) => (v && v.trim() ? v.trim() : undefined);
