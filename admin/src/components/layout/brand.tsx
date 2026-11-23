import { cn } from "@/lib/utils";

/** The app mark: an ink square with "PE" (PAC Easy). */
export function BrandMark({ className }: { className?: string }) {
  return (
    <span
      aria-hidden
      className={cn(
        "flex shrink-0 items-center justify-center rounded-lg bg-primary font-semibold tracking-tight text-primary-foreground shadow-xs",
        className,
      )}
    >
      PE
    </span>
  );
}
