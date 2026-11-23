"use client";

import * as React from "react";
import { Popover as PopoverPrimitive } from "@base-ui/react/popover";
import { XIcon } from "lucide-react";
import { useIsPhone } from "@/hooks/use-form-factor";
import { cn } from "@/lib/utils";

/**
 * The surface every picker (select, date, range, month) opens in. Desktop and tablet: a popover
 * anchored to the field. Phone: a bottom sheet over a scrim with a grab handle and a title, like
 * the reference's DropdownMenu, so a thumb can reach every option.
 */
const SHEET_POSITIONER = "fixed! inset-x-0! top-auto! bottom-0! transform-none!";
const SHEET_POPUP =
  "w-full! max-w-none! min-w-0! max-h-[88dvh]! rounded-t-3xl! rounded-b-none! bg-surface-raised pb-[max(0.75rem,env(safe-area-inset-bottom))] shadow-xl ring-0 duration-200 data-open:animate-in data-open:fade-in-0 data-open:slide-in-from-bottom-10 data-closed:animate-out data-closed:fade-out-0 data-closed:slide-out-to-bottom-10";

export function PickerPopover({
  open,
  onOpenChange,
  trigger,
  title,
  align = "start",
  className,
  children,
}: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  /** The field button. Rendered as the popover trigger. */
  trigger: React.ReactElement;
  /** Sheet heading on a phone (the field label). */
  title?: React.ReactNode;
  align?: "start" | "center" | "end";
  className?: string;
  children: React.ReactNode;
}) {
  const sheet = useIsPhone();
  return (
    <PopoverPrimitive.Root open={open} onOpenChange={onOpenChange}>
      <PopoverPrimitive.Trigger render={trigger} />
      <PopoverPrimitive.Portal>
        {sheet ? (
          <PopoverPrimitive.Backdrop className="fixed inset-0 z-50 bg-scrim transition-opacity duration-150 data-ending-style:opacity-0 data-starting-style:opacity-0" />
        ) : null}
        <PopoverPrimitive.Positioner side="bottom" align={align} sideOffset={6} collisionPadding={12} className={cn("isolate z-50 outline-none", sheet && SHEET_POSITIONER)}>
          <PopoverPrimitive.Popup
            data-slot="picker"
            className={cn(
              "z-50 flex max-h-(--available-height) origin-(--transform-origin) flex-col overflow-hidden rounded-xl bg-popover text-sm text-popover-foreground shadow-lg ring-1 ring-foreground/10 outline-none",
              !sheet && "duration-100 data-open:animate-in data-open:fade-in-0 data-open:zoom-in-97 data-closed:animate-out data-closed:fade-out-0 data-closed:zoom-out-97",
              className,
              sheet && SHEET_POPUP,
            )}
          >
            {sheet ? (
              <div className="flex flex-none flex-col items-center gap-2 px-5 pt-2.5 pb-1">
                <span aria-hidden className="h-1 w-8 rounded-pill bg-border-strong" />
                {title ? (
                  <PopoverPrimitive.Title className="flex w-full items-center justify-between text-md font-semibold text-strong">
                    {title}
                    <PopoverPrimitive.Close aria-label="Close" className="-mr-2 flex size-10 items-center justify-center rounded-full text-muted-foreground active:bg-surface-active">
                      <XIcon className="size-5" />
                    </PopoverPrimitive.Close>
                  </PopoverPrimitive.Title>
                ) : null}
              </div>
            ) : null}
            {children}
          </PopoverPrimitive.Popup>
        </PopoverPrimitive.Positioner>
      </PopoverPrimitive.Portal>
    </PopoverPrimitive.Root>
  );
}

const SIZE = {
  sm: "h-control-sm gap-1.5 px-2.5 text-control-sm [&_svg]:size-3.5",
  default: "h-control-md gap-2 px-2.5 text-base md:text-control [&_svg]:size-4",
  lg: "h-control-lg gap-2 px-3 text-md [&_svg]:size-4",
} as const;

/**
 * The closed field: looks like an Input (border, focus ring, invalid state), shows a leading
 * icon, the value or a muted placeholder, an optional clear ×, and a trailing chevron.
 */
export const PickerTrigger = React.forwardRef<
  HTMLButtonElement,
  Omit<React.ComponentProps<"button">, "value"> & {
    icon?: React.ComponentType<{ className?: string }>;
    display?: React.ReactNode;
    placeholder?: string;
    size?: keyof typeof SIZE;
    invalid?: boolean;
    onClear?: () => void;
    trailing?: React.ReactNode;
  }
>(function PickerTrigger({ icon: Icon, display, placeholder, size = "default", invalid, onClear, trailing, className, disabled, ...props }, ref) {
  const empty = display === undefined || display === null || display === "";
  return (
    <button
      ref={ref}
      type="button"
      disabled={disabled}
      data-invalid={invalid ? "" : undefined}
      data-empty={empty ? "" : undefined}
      className={cn(
        "group/picker relative flex w-full min-w-0 items-center rounded-md border border-input bg-card text-left text-strong transition-colors outline-none select-none",
        "hover:not-disabled:border-border-strong focus-visible:border-ring focus-visible:shadow-focus aria-expanded:border-ring aria-expanded:shadow-focus",
        "disabled:cursor-not-allowed disabled:bg-surface-sunken disabled:text-muted-foreground data-invalid:border-destructive",
        SIZE[size],
        className,
      )}
      {...props}
    >
      {Icon ? <Icon className="shrink-0 text-muted-foreground" /> : null}
      <span className={cn("min-w-0 flex-1 truncate tabular-nums", empty && "text-subtle")}>{empty ? placeholder : display}</span>
      {!empty && onClear && !disabled ? (
        <span
          role="button"
          tabIndex={-1}
          aria-label="Clear"
          onPointerDown={(e) => e.stopPropagation()}
          onClick={(e) => {
            e.stopPropagation();
            e.preventDefault();
            onClear();
          }}
          className="-mr-1 flex size-5 shrink-0 items-center justify-center rounded-sm text-muted-foreground opacity-0 transition-opacity group-hover/picker:opacity-100 hover:bg-surface-active hover:text-strong phone:opacity-100"
        >
          <XIcon className="size-3.5!" />
        </span>
      ) : null}
      {trailing}
    </button>
  );
});
