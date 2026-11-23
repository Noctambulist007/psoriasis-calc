"use client";

import * as React from "react";
import { cn } from "@/lib/utils";
import { InboxIcon, type LucideIcon } from "lucide-react";

import { useUiLabels } from "@/components/ui/ui-labels";

/**
 * Shared layout for the empty, error and no-permission states (prototype "No records match"):
 * a neutral 40px bordered icon square, a title, one line of help and an optional action.
 */
function StateMessage({
  icon: Icon,
  title,
  description,
  action,
  role,
  className,
  compact,
}: {
  icon: LucideIcon;
  title: React.ReactNode;
  description?: React.ReactNode;
  action?: React.ReactNode;
  role?: "status" | "alert";
  className?: string;
  /** Less vertical padding, for use inside cards and panels. */
  compact?: boolean;
}) {
  return (
    <div
      role={role}
      data-slot="state-message"
      className={cn(
        "flex flex-col items-center gap-2.5 px-4 text-center",
        compact ? "py-8" : "py-14",
        className,
      )}
    >
      <span className="flex size-10 items-center justify-center rounded-lg border border-input text-muted-foreground">
        <Icon className="size-4.5" aria-hidden />
      </span>
      <span className="font-semibold text-strong">{title}</span>
      {description ? (
        <span className="max-w-sm text-table text-muted-foreground">{description}</span>
      ) : null}
      {action ? <div className="mt-1 flex flex-wrap justify-center gap-2">{action}</div> : null}
    </div>
  );
}

function EmptyState({
  icon = InboxIcon,
  title,
  description,
  action,
  className,
  compact,
}: {
  icon?: LucideIcon;
  title?: React.ReactNode;
  description?: React.ReactNode;
  /** Usually one button, e.g. "Clear search" or "Create party". */
  action?: React.ReactNode;
  className?: string;
  compact?: boolean;
}) {
  const labels = useUiLabels();
  return (
    <StateMessage
      icon={icon}
      role="status"
      title={title ?? labels.states.emptyTitle}
      description={description ?? labels.states.emptyDescription}
      action={action}
      className={className}
      compact={compact}
    />
  );
}

export { EmptyState, StateMessage };
