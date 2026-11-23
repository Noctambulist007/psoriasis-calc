import { Skeleton } from "@/components/ui/skeleton";

/** Placeholder while the session and /me/context load: same geometry as the shell, no shift. */
export function ShellSkeleton({ label }: { label: string }) {
  return (
    <div className="flex h-dvh flex-col bg-background" aria-busy role="status" aria-label={label}>
      <div className="flex h-16 flex-none items-center gap-2 px-3">
        <Skeleton className="size-12" />
        <Skeleton className="h-5 w-28" />
        <div className="flex min-w-0 flex-1 md:pl-14 lg:pl-20 xl:pl-24">
          <Skeleton className="h-12 w-full max-w-180 rounded-pill" />
        </div>
        <Skeleton className="size-10 rounded-full" />
      </div>
      <div className="flex min-h-0 flex-1">
        <div className="hidden w-66 flex-none flex-col gap-2 px-2 pt-2.5 lg:flex">
          {Array.from({ length: 9 }, (_, i) => (
            <Skeleton key={i} className="h-10 w-full rounded-pill" />
          ))}
        </div>
        <div className="flex min-w-0 flex-1 flex-col gap-4 rounded-t-2xl bg-card p-4 md:mx-3 md:mb-3 md:rounded-2xl md:p-6 lg:ml-0">
          <Skeleton className="h-7 w-56" />
          <Skeleton className="h-4 w-80 max-w-full" />
          <Skeleton className="h-64 w-full" />
        </div>
      </div>
    </div>
  );
}
