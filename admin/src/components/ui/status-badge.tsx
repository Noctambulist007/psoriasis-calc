import * as React from "react";
import { cn } from "@/lib/utils";

import { Badge } from "@/components/ui/badge";

/**
 * Status chip (prototype .vela-badge--dot): 4px radius, a dot, functional color only
 * (brief 8.1). Document statuses map to fixed tones: draft gray, pending amber, posted green,
 * cancelled red. Any other status passes an explicit `tone`.
 */
export type StatusTone = "neutral" | "success" | "warning" | "danger" | "info";

export type DocumentStatusKey = "draft" | "pending" | "pending_approval" | "posted" | "cancelled";

const DOCUMENT_TONES: Record<DocumentStatusKey, StatusTone> = {
  draft: "neutral",
  pending: "warning",
  pending_approval: "warning",
  posted: "success",
  cancelled: "danger",
};

const DEFAULT_LABELS: Record<DocumentStatusKey, string> = {
  draft: "Draft",
  pending: "Pending",
  pending_approval: "Pending approval",
  posted: "Posted",
  cancelled: "Cancelled",
};

const TONE_VARIANT = {
  neutral: "secondary",
  success: "success",
  warning: "warning",
  danger: "destructive",
  info: "info",
} as const satisfies Record<StatusTone, string>;

type StatusBadgeProps = Omit<React.ComponentProps<"span">, "children"> & {
  /** A document status. Sets the tone and, without `children`, the English label. */
  status?: DocumentStatusKey;
  /** Overrides the tone (use for non-document statuses: active, archived, valid…). */
  tone?: StatusTone;
  /** The visible label, already translated. */
  children?: React.ReactNode;
  /** Show the leading dot. Default true. */
  dot?: boolean;
};

function StatusBadge({
  status,
  tone,
  children,
  dot = true,
  className,
  ...props
}: StatusBadgeProps) {
  const resolvedTone = tone ?? (status ? DOCUMENT_TONES[status] : "neutral");
  return (
    <Badge
      variant={TONE_VARIANT[resolvedTone]}
      data-slot="status-badge"
      data-tone={resolvedTone}
      className={cn("h-5 gap-1 text-badge", className)}
      {...props}
    >
      {dot ? <span aria-hidden className="size-1.5 shrink-0 rounded-full bg-current" /> : null}
      {children ?? (status ? DEFAULT_LABELS[status] : null)}
    </Badge>
  );
}

function documentStatusTone(status: DocumentStatusKey): StatusTone {
  return DOCUMENT_TONES[status];
}

export { StatusBadge, documentStatusTone };
