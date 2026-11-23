"use client";

import * as React from "react";
import { cn } from "@/lib/utils";

import {
  AlertDialog,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogTitle,
  AlertDialogTrigger,
} from "@/components/ui/alert-dialog";
import { Button } from "@/components/ui/button";
import { Spinner } from "@/components/ui/spinner";
import { Textarea } from "@/components/ui/textarea";
import { useUiLabels } from "@/components/ui/ui-labels";

/**
 * Confirmation for anything that changes data (brief 8.3). The description states exactly what
 * will happen: "Post invoice PI-2026-00012? Stock and balance will change." Cancelling a
 * document needs a reason, so `requireReason` adds a required reason field.
 *
 * `onConfirm` may return a promise: the dialog shows a pending state, closes when it resolves
 * and stays open (so the caller can show the error) when it rejects.
 */
export interface ConfirmDialogProps {
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
  /** Optional element that opens the dialog (uncontrolled use). */
  trigger?: React.ReactElement;
  title: React.ReactNode;
  description: React.ReactNode;
  /** Verb-first and specific: "Post invoice", "Cancel 3 invoices". */
  confirmLabel: React.ReactNode;
  cancelLabel?: React.ReactNode;
  variant?: "default" | "destructive";
  requireReason?: boolean;
  reasonLabel?: React.ReactNode;
  onConfirm: (reason?: string) => void | Promise<unknown>;
  /** Force the pending state (e.g. a mutation's isPending). */
  pending?: boolean;
}

function ConfirmDialog({
  open: openProp,
  onOpenChange,
  trigger,
  title,
  description,
  confirmLabel,
  cancelLabel,
  variant = "default",
  requireReason = false,
  reasonLabel,
  onConfirm,
  pending: pendingProp,
}: ConfirmDialogProps) {
  const labels = useUiLabels();
  const [uncontrolledOpen, setUncontrolledOpen] = React.useState(false);
  const [reason, setReason] = React.useState("");
  const [running, setRunning] = React.useState(false);
  const reasonId = React.useId();

  const open = openProp ?? uncontrolledOpen;
  const pending = pendingProp === true || running;
  const reasonMissing = requireReason && reason.trim() === "";

  const setOpen = (next: boolean) => {
    if (!next && pending) return;
    if (!next) setReason("");
    if (openProp === undefined) setUncontrolledOpen(next);
    onOpenChange?.(next);
  };

  const confirm = async () => {
    if (reasonMissing || pending) return;
    const result = onConfirm(requireReason ? reason.trim() : undefined);
    if (result instanceof Promise) {
      setRunning(true);
      try {
        await result;
        setRunning(false);
        setOpen(false);
      } catch {
        setRunning(false);
      }
      return;
    }
    setOpen(false);
  };

  return (
    <AlertDialog open={open} onOpenChange={setOpen}>
      {trigger ? <AlertDialogTrigger render={trigger} /> : null}
      <AlertDialogContent className="gap-0 p-0 data-[size=default]:max-w-[calc(100%-2rem)] data-[size=default]:sm:max-w-110">
        <div className="flex flex-col gap-2.5 px-6 pt-6">
          <AlertDialogTitle className="text-xl font-semibold text-strong">{title}</AlertDialogTitle>
          <AlertDialogDescription className="text-kv text-body">
            {description}
          </AlertDialogDescription>
        </div>
        {requireReason ? (
          <div className="flex flex-col gap-1.5 px-6 pt-4">
            <label htmlFor={reasonId} className="text-sm font-medium text-strong">
              {reasonLabel ?? labels.confirm.reason}
            </label>
            <Textarea
              id={reasonId}
              value={reason}
              onChange={(event) => setReason(event.target.value)}
              rows={3}
              maxLength={500}
              aria-required
            />
            <span className="text-xs text-muted-foreground">{labels.confirm.reasonHint}</span>
          </div>
        ) : null}
        <div className="flex flex-col-reverse gap-2 p-6 sm:flex-row sm:justify-end">
          <Button variant="ghost" onClick={() => setOpen(false)} disabled={pending}>
            {cancelLabel ?? labels.confirm.cancel}
          </Button>
          <Button
            variant={variant === "destructive" ? "destructive" : "default"}
            onClick={() => void confirm()}
            disabled={pending || reasonMissing}
            className={cn(pending && "cursor-progress")}
          >
            {pending ? <Spinner aria-hidden /> : null}
            {confirmLabel}
          </Button>
        </div>
      </AlertDialogContent>
    </AlertDialog>
  );
}

export { ConfirmDialog };
