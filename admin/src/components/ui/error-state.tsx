"use client";

import * as React from "react";
import { RefreshCwIcon, TriangleAlertIcon } from "lucide-react";

import { Button } from "@/components/ui/button";
import { StateMessage } from "@/components/ui/empty-state";
import { useUiLabels } from "@/components/ui/ui-labels";

/** A load failure with a retry button (brief 8.3: every page has an error state with retry). */
function ErrorState({
  title,
  description,
  onRetry,
  retrying,
  className,
  compact,
}: {
  title?: React.ReactNode;
  /** The problem-details message for the error code, already translated. */
  description?: React.ReactNode;
  onRetry?: () => void;
  retrying?: boolean;
  className?: string;
  compact?: boolean;
}) {
  const labels = useUiLabels();
  return (
    <StateMessage
      icon={TriangleAlertIcon}
      role="alert"
      title={title ?? labels.states.errorTitle}
      description={description ?? labels.states.errorDescription}
      className={className}
      compact={compact}
      action={
        onRetry ? (
          <Button variant="secondary" size="sm" onClick={onRetry} disabled={retrying}>
            <RefreshCwIcon className={retrying ? "animate-spin" : undefined} aria-hidden />
            {labels.states.retry}
          </Button>
        ) : null
      }
    />
  );
}

export { ErrorState };
