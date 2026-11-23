import * as React from "react";
import { cn } from "@/lib/utils";

/**
 * Page title row (brief 8.2): title and one-line description on the left, the single primary
 * action (plus optional secondary actions) on the right. Wraps under the title on narrow screens.
 * On a phone the primary action (the last action, when it is a default-variant Button) floats
 * above the bottom navigation bar as an extended action button (globals.css, "page-header-actions").
 */
function PageHeader({
  title,
  description,
  actions,
  className,
  children,
}: {
  title: React.ReactNode;
  description?: React.ReactNode;
  /** Buttons, primary last. Primary actions always carry a text label. */
  actions?: React.ReactNode;
  className?: string;
  /** Extra content under the title row, e.g. tabs. */
  children?: React.ReactNode;
}) {
  return (
    <header data-slot="page-header" className={cn("flex flex-col gap-3", className)}>
      {typeof title === "string" ? <title>{`${title} · PAC Easy Admin`}</title> : null}
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div className="flex max-w-180 min-w-0 flex-col gap-0.5">
          <h1 className="text-2xl font-semibold tracking-tight text-strong">{title}</h1>
          {description ? (
            <p className="text-muted-foreground phone:text-sm">{description}</p>
          ) : null}
        </div>
        {actions ? (
          <div data-slot="page-header-actions" className="flex flex-wrap items-center gap-2">
            {actions}
          </div>
        ) : null}
      </div>
      {children}
    </header>
  );
}

export { PageHeader };
