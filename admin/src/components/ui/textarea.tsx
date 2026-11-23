import * as React from "react";
import { cn } from "@/lib/utils";

function Textarea({ className, ...props }: React.ComponentProps<"textarea">) {
  return (
    <textarea
      data-slot="textarea"
      className={cn(
        "flex field-sizing-content min-h-22 w-full rounded-md border border-input bg-card px-2.5 py-2.5 text-base text-strong transition-colors outline-none placeholder:text-subtle hover:not-focus-visible:not-disabled:border-border-strong focus-visible:border-ring focus-visible:shadow-focus disabled:cursor-not-allowed disabled:bg-surface-sunken disabled:text-muted-foreground aria-invalid:border-destructive aria-invalid:ring-3 aria-invalid:ring-destructive/20 md:text-control dark:aria-invalid:border-destructive/50 dark:aria-invalid:ring-destructive/40",
        className,
      )}
      {...props}
    />
  );
}

export { Textarea };
