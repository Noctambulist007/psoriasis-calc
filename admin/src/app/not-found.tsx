import Link from "next/link";

export default function NotFound() {
  return (
    <div className="flex min-h-dvh flex-col items-center justify-center gap-3 bg-background p-6 text-center">
      <span className="text-3xl font-semibold tracking-tight text-strong">Page not found</span>
      <p className="max-w-sm text-muted-foreground">That screen doesn&apos;t exist, or the link is out of date.</p>
      <Link href="/" className="mt-2 inline-flex h-control-md items-center rounded-md bg-primary px-4 text-control font-medium text-primary-foreground">
        Back to the dashboard
      </Link>
    </div>
  );
}
