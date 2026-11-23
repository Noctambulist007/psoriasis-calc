"use client";

import { cn } from "@/lib/utils";
import { RefreshCw } from "lucide-react";
import type { CSSProperties } from "react";
import { PULL_THRESHOLD, type PullToRefresh } from "@/hooks/use-pull-to-refresh";

/**
 * The pull-to-refresh disc: it slides down from under the app bar as the content is pulled,
 * turning with the pull, and spins while the screen's data reloads.
 */
export function PullIndicator({ distance, dragging, refreshing }: PullToRefresh) {
  const progress = Math.min(1, distance / PULL_THRESHOLD);
  const style = {
    "--pull": `${distance}px`,
    "--pull-turn": `${progress * 270}deg`,
  } as CSSProperties;

  return (
    <>
      <div
        aria-hidden
        style={style}
        className={cn(
          "pointer-events-none absolute -top-12 left-1/2 z-20 -translate-x-1/2 translate-y-(--pull)",
          !dragging && "transition-transform duration-200 ease-standard",
          distance === 0 && "invisible",
        )}
      >
        <span
          className={cn(
            "flex size-10 items-center justify-center rounded-full border border-border bg-surface-raised shadow-md transition-colors",
            progress >= 1 || refreshing ? "text-strong" : "text-muted-foreground",
          )}
        >
          <RefreshCw className={cn("size-5 rotate-(--pull-turn)", refreshing && "animate-spin")} />
        </span>
      </div>
      <span role="status" className="sr-only">
        {refreshing ? "Refreshing" : ""}
      </span>
    </>
  );
}
