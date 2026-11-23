import Link from "next/link";
import type { ReactNode } from "react";
import { BrandMark } from "@/components/layout/brand";
import { ThemeToggle } from "@/components/layout/theme-toggle";

/** Frame for the public pages (privacy policy, account deletion): no sign-in, readable width. */
export function PublicPage({ eyebrow, title, subtitle, children }: { eyebrow: string; title: string; subtitle: ReactNode; children: ReactNode }) {
  return (
    <div className="min-h-dvh bg-background pt-safe pb-safe">
      <header className="mx-auto flex max-w-3xl items-center justify-between px-5 py-4">
        <Link href="/privacy-policy/" className="flex items-center gap-2.5 rounded-lg outline-none focus-visible:shadow-focus">
          <BrandMark className="size-9 rounded-xl text-sm" />
          <span className="font-semibold text-strong">PAC Easy</span>
        </Link>
        <ThemeToggle />
      </header>
      <main className="mx-auto flex max-w-3xl flex-col gap-6 px-5 pb-16">
        <div className="flex flex-col gap-2">
          <span className="text-2xs font-semibold tracking-wider text-muted-foreground uppercase">{eyebrow}</span>
          <h1 className="text-3xl font-semibold tracking-tight text-strong phone:text-2xl">{title}</h1>
          <p className="text-muted-foreground">{subtitle}</p>
        </div>
        {children}
        <footer className="border-t border-border pt-5 text-xs text-muted-foreground">
          © {new Date().getFullYear()} PAC Easy Team. All rights reserved. ·{" "}
          <Link href="/privacy-policy/" className="text-link hover:underline">
            Privacy policy
          </Link>{" "}
          ·{" "}
          <Link href="/account-deletion/" className="text-link hover:underline">
            Delete account
          </Link>
        </footer>
      </main>
    </div>
  );
}

export function Section({ title, children }: { title: string; children: ReactNode }) {
  return (
    <section className="flex flex-col gap-2.5 rounded-2xl border border-border bg-card p-6 phone:p-5">
      <h2 className="text-md font-semibold text-strong">{title}</h2>
      <div className="flex flex-col gap-2.5 text-kv leading-relaxed text-body [&_strong]:font-semibold [&_strong]:text-strong">{children}</div>
    </section>
  );
}
