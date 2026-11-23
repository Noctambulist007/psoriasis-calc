"use client";

import * as React from "react";
import { Dialog as DialogPrimitive } from "@base-ui/react/dialog";
import { cn } from "@/lib/utils";
import { ChevronDownIcon, ChevronUpIcon, Maximize2Icon, Minimize2Icon, XIcon } from "lucide-react";

import { Button } from "@/components/ui/button";
import { ConfirmDialog } from "@/components/ui/confirm-dialog";
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";
import { useUiLabels } from "@/components/ui/ui-labels";

/**
 * Right-side panel for every create, view and edit (brief 8.6, ADR-0015), on Base UI Dialog:
 * focus is trapped, Esc closes, focus returns to the element that opened it (the row).
 *
 * Widths: sm 420 (simple masters) · md 560 (party, item, employee) · lg 720 (vouchers) ·
 * xl 960 (documents with lines). Full screen under 768px; Expand toggles full width on desktop.
 * A `dirty` panel asks before closing. On a phone it is an Android full-screen dialog: it slides
 * up from the bottom, Close sits first in the header, and the footer buttons share the width.
 */
export type SidePanelSize = "sm" | "md" | "lg" | "xl";

const SIZE_CLASS: Record<SidePanelSize, string> = {
  sm: "md:w-105",
  md: "md:w-140",
  lg: "md:w-180",
  xl: "md:w-240",
};

const FOCUSABLE =
  'input:not([disabled]):not([type="hidden"]), select:not([disabled]), textarea:not([disabled]), button:not([disabled]), [tabindex]:not([tabindex="-1"])';

export interface SidePanelProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  size?: SidePanelSize;
  title: React.ReactNode;
  /** Muted line under the title: the document number, code or "Draft · number on posting". */
  subtitle?: React.ReactNode;
  /** Usually a <StatusBadge> shown next to the title in View mode. */
  status?: React.ReactNode;
  /** Unsaved changes: closing asks "Discard changes?" first. */
  dirty?: boolean;
  /** Show the Expand button (desktop only). Default true. */
  expandable?: boolean;
  /** View mode previous/next record arrows. */
  onPrevious?: () => void;
  onNext?: () => void;
  /** Extra header buttons (Print, Edit…), placed before Expand and Close. */
  headerActions?: React.ReactNode;
  /** Sticky footer, usually <SidePanelFooter>. */
  footer?: React.ReactNode;
  children: React.ReactNode;
  className?: string;
}

/** Lets footer buttons close through the same dirty check as Esc and the X button. */
const SidePanelContext = React.createContext<{ requestClose: () => void } | null>(null);

function IconAction({
  label,
  onClick,
  children,
}: {
  label: string;
  onClick: () => void;
  children: React.ReactNode;
}) {
  return (
    <Tooltip>
      <TooltipTrigger
        render={<Button variant="ghost" size="icon-sm" aria-label={label} onClick={onClick} />}
      >
        {children}
      </TooltipTrigger>
      <TooltipContent side="bottom">{label}</TooltipContent>
    </Tooltip>
  );
}

function SidePanel({
  open,
  onOpenChange,
  size = "md",
  title,
  subtitle,
  status,
  dirty = false,
  expandable = true,
  onPrevious,
  onNext,
  headerActions,
  footer,
  children,
  className,
}: SidePanelProps) {
  const labels = useUiLabels();
  const [expanded, setExpanded] = React.useState(false);
  const [confirmOpen, setConfirmOpen] = React.useState(false);
  const bodyRef = React.useRef<HTMLDivElement>(null);
  const closeRef = React.useRef<HTMLButtonElement>(null);
  const popupRef = React.useRef<HTMLDivElement>(null);

  const requestClose = () => {
    if (dirty) {
      setConfirmOpen(true);
      return;
    }
    onOpenChange(false);
  };

  const handleOpenChange = (next: boolean) => {
    if (next) onOpenChange(true);
    else requestClose();
  };

  return (
    <SidePanelContext.Provider value={{ requestClose }}>
      <DialogPrimitive.Root
        open={open}
        onOpenChange={handleOpenChange}
        onOpenChangeComplete={(isOpen) => {
          if (!isOpen) setExpanded(false);
        }}
      >
        <DialogPrimitive.Portal>
          <DialogPrimitive.Backdrop
            data-slot="side-panel-overlay"
            className="fixed inset-0 z-50 bg-scrim transition-opacity duration-150 data-ending-style:opacity-0 data-starting-style:opacity-0"
          />
          <DialogPrimitive.Popup
            ref={popupRef}
            data-slot="side-panel"
            data-size={size}
            data-expanded={expanded ? "" : undefined}
            initialFocus={() =>
              bodyRef.current?.querySelector<HTMLElement>(FOCUSABLE) ?? popupRef.current
            }
            className={cn(
              "fixed inset-y-0 right-0 z-50 flex w-full max-w-full flex-col bg-card text-sm text-body shadow-lg outline-none",
              "transition-[width,transform,opacity] duration-[180ms] ease-standard data-ending-style:translate-x-8 data-ending-style:opacity-0 data-starting-style:translate-x-8 data-starting-style:opacity-0",
              "phone:duration-200 phone:data-ending-style:translate-x-0 phone:data-ending-style:translate-y-10 phone:data-starting-style:translate-x-0 phone:data-starting-style:translate-y-10",
              expanded ? "md:w-full" : cn(SIZE_CLASS[size], "md:rounded-l-panel"),
              className,
            )}
          >
            <div className="flex flex-none items-center gap-2.5 border-b border-border py-3.5 pr-4 pl-5 phone:min-h-app-bar phone:gap-1 phone:py-2 phone:pt-[max(0.5rem,env(safe-area-inset-top))] phone:pr-2 phone:pl-2">
              <div className="flex min-w-0 flex-1 flex-col gap-0.5 phone:pl-1">
                <div className="flex min-w-0 items-center gap-2">
                  <DialogPrimitive.Title className="truncate text-md font-semibold text-strong">
                    {title}
                  </DialogPrimitive.Title>
                  {status}
                </div>
                {subtitle ? (
                  <DialogPrimitive.Description className="truncate text-xs text-muted-foreground tabular-nums">
                    {subtitle}
                  </DialogPrimitive.Description>
                ) : null}
              </div>
              {headerActions}
              {onPrevious ? (
                <IconAction label={labels.panel.previous} onClick={onPrevious}>
                  <ChevronUpIcon />
                </IconAction>
              ) : null}
              {onNext ? (
                <IconAction label={labels.panel.next} onClick={onNext}>
                  <ChevronDownIcon />
                </IconAction>
              ) : null}
              {expandable ? (
                <span className="hidden md:contents">
                  <IconAction
                    label={expanded ? labels.panel.collapse : labels.panel.expand}
                    onClick={() => setExpanded((value) => !value)}
                  >
                    {expanded ? <Minimize2Icon /> : <Maximize2Icon />}
                  </IconAction>
                </span>
              ) : null}
              <Tooltip>
                <TooltipTrigger
                  render={
                    <Button
                      ref={closeRef}
                      variant="ghost"
                      size="icon-sm"
                      aria-label={labels.panel.close}
                      onClick={requestClose}
                      className="phone:order-first phone:size-control-md"
                    />
                  }
                >
                  <XIcon className="size-4.5" />
                </TooltipTrigger>
                <TooltipContent side="bottom">{labels.panel.close}</TooltipContent>
              </Tooltip>
            </div>
            <div
              ref={bodyRef}
              data-slot="side-panel-body"
              className="scrollbar-thin flex min-h-0 flex-1 flex-col gap-5 overflow-y-auto overscroll-contain p-5 phone:p-4 *:shrink-0"
            >
              {children}
            </div>
            {footer}
            {/* Inside the popup so Base UI treats it as a nested dialog (focus stays sane). */}
            <ConfirmDialog
              open={confirmOpen}
              onOpenChange={setConfirmOpen}
              title={labels.panel.discardTitle}
              description={labels.panel.discardDescription}
              confirmLabel={labels.panel.discardConfirm}
              cancelLabel={labels.panel.keepEditing}
              variant="destructive"
              onConfirm={() => onOpenChange(false)}
            />
          </DialogPrimitive.Popup>
        </DialogPrimitive.Portal>
      </DialogPrimitive.Root>
    </SidePanelContext.Provider>
  );
}

/**
 * Sticky footer: optional server-calculated summary on the left ("Total 1,250.00 Tk"), actions on
 * the right in the order Cancel · Save draft · Save · Post. View mode (prototype): [start: ghost
 * danger Archive/Cancel document] · · · Print (secondary) · Edit (primary).
 */
function SidePanelFooter({
  summary,
  start,
  children,
  className,
}: {
  summary?: React.ReactNode;
  /** Left-aligned action, e.g. a ghost "Archive" / "Cancel document" (prototype View footer). */
  start?: React.ReactNode;
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <div
      data-slot="side-panel-footer"
      className={cn(
        "flex flex-none flex-wrap items-center gap-2 border-t border-border bg-card px-4 py-3 pb-[max(0.75rem,env(safe-area-inset-bottom))]",
        className,
      )}
    >
      {summary ? (
        <div className="text-xs text-muted-foreground tabular-nums [&_b]:text-sm [&_b]:font-semibold [&_b]:text-strong">
          {summary}
        </div>
      ) : null}
      {start}
      <div className="flex flex-1 flex-wrap items-center justify-end gap-2 phone:*:h-control-lg phone:*:flex-1">
        {children}
      </div>
    </div>
  );
}

/** The footer's Cancel button: closes like Esc does, asking first when the form is dirty. */
function SidePanelCancel({
  children,
  ...props
}: Omit<React.ComponentProps<typeof Button>, "onClick">) {
  const context = React.useContext(SidePanelContext);
  return (
    <Button variant="ghost" onClick={() => context?.requestClose()} {...props}>
      {children}
    </Button>
  );
}

/** Uppercase section heading inside a panel body (prototype "Identity", "Address"). */
function SidePanelSection({
  title,
  children,
  className,
}: {
  title?: React.ReactNode;
  children: React.ReactNode;
  className?: string;
}) {
  return (
    <section className={cn("flex flex-col gap-3.5", className)}>
      {title ? (
        <h3 className="text-2xs font-semibold tracking-wider text-muted-foreground uppercase">
          {title}
        </h3>
      ) : null}
      {children}
    </section>
  );
}

export { SidePanel, SidePanelCancel, SidePanelFooter, SidePanelSection };
