"use client";

import { Dialog as DialogPrimitive } from "@base-ui/react/dialog";
import { CornerDownLeft, Search, Stethoscope, UsersRound, type LucideIcon } from "lucide-react";
import { useRouter } from "next/navigation";
import { useMemo, useState } from "react";
import { useAppNavigation } from "@/hooks/use-app-navigation";
import type { User } from "@/lib/types";
import { cn } from "@/lib/utils";

interface Entry {
  key: string;
  label: string;
  hint: string;
  icon: LucideIcon;
  href: string;
}

/**
 * Search palette (⌘K, Ctrl+K or "/"): jump to any screen, or find doctors by name, phone or
 * hospital. ↑/↓ move, Enter opens.
 */
export function CommandMenu({ me, open, onOpenChange }: { me: User; open: boolean; onOpenChange: (open: boolean) => void }) {
  const router = useRouter();
  const { categories } = useAppNavigation(me);
  const [query, setQuery] = useState("");
  const [index, setIndex] = useState(0);

  const pages = useMemo<Entry[]>(
    () =>
      categories.flatMap((c) =>
        c.modules.flatMap((m) =>
          m.subs.length > 1
            ? m.subs.map((s) => ({ key: s.key, label: s.label === m.label ? m.label : `${m.label} · ${s.label}`, hint: c.label, icon: m.icon, href: s.route }))
            : [{ key: m.key, label: m.label, hint: c.label, icon: m.icon, href: m.route }],
        ),
      ),
    [categories],
  );

  const q = query.trim().toLowerCase();
  // Matching pages first (Enter opens the best page), then doctor & patient searches for the same text.
  const entries: Entry[] = [
    ...pages.filter((p) => !q || p.label.toLowerCase().includes(q) || p.hint.toLowerCase().includes(q)),
    ...(q
      ? [
          { key: "find-doctor", label: `Find doctors matching “${query.trim()}”`, hint: "Doctors", icon: Stethoscope, href: `/users/?search=${encodeURIComponent(query.trim())}` },
          { key: "find-patient", label: `Find patients matching “${query.trim()}”`, hint: "Patients", icon: UsersRound, href: `/patients/?search=${encodeURIComponent(query.trim())}` },
        ]
      : []),
  ];
  const active = Math.min(index, Math.max(entries.length - 1, 0));

  const go = (entry: Entry | undefined) => {
    if (!entry) return;
    onOpenChange(false);
    setQuery("");
    router.push(entry.href);
  };

  return (
    <DialogPrimitive.Root open={open} onOpenChange={onOpenChange}>
      <DialogPrimitive.Portal>
        <DialogPrimitive.Backdrop className="fixed inset-0 z-50 bg-scrim transition-opacity duration-150 data-ending-style:opacity-0 data-starting-style:opacity-0" />
        <DialogPrimitive.Popup className="fixed top-[12dvh] left-1/2 z-50 flex max-h-[70dvh] w-[min(36rem,calc(100vw-2rem))] -translate-x-1/2 flex-col overflow-hidden rounded-3xl bg-surface-raised shadow-xl ring-1 ring-foreground/10 outline-none transition-[opacity,transform] duration-150 data-ending-style:scale-98 data-ending-style:opacity-0 data-starting-style:scale-98 data-starting-style:opacity-0 phone:top-3">
          <DialogPrimitive.Title className="sr-only">Search</DialogPrimitive.Title>
          <div className="flex items-center gap-3 border-b border-border px-4">
            <Search className="size-4.5 text-muted-foreground" aria-hidden />
            <input
              autoFocus
              value={query}
              onChange={(e) => {
                setQuery(e.target.value);
                setIndex(0);
              }}
              onKeyDown={(e) => {
                if (e.key === "ArrowDown") {
                  e.preventDefault();
                  setIndex((i) => Math.min(i + 1, entries.length - 1));
                } else if (e.key === "ArrowUp") {
                  e.preventDefault();
                  setIndex((i) => Math.max(i - 1, 0));
                } else if (e.key === "Enter") {
                  e.preventDefault();
                  go(entries[active]);
                }
              }}
              placeholder="Search pages, doctors, or patients…"
              className="h-14 min-w-0 flex-1 bg-transparent text-md text-strong outline-none placeholder:text-subtle"
            />
          </div>
          <ul className="min-h-0 overflow-y-auto p-2" role="listbox" aria-label="Results">
            {entries.length === 0 ? <li className="px-3 py-8 text-center text-table text-muted-foreground">No pages match.</li> : null}
            {entries.map((entry, i) => {
              const Icon = entry.icon;
              return (
                <li key={entry.key} role="option" aria-selected={i === active}>
                  <button
                    type="button"
                    onMouseMove={() => setIndex(i)}
                    onClick={() => go(entry)}
                    className={cn("flex h-11 w-full items-center gap-3 rounded-xl px-3 text-left text-kv outline-none", i === active ? "bg-surface-active text-strong" : "text-body")}
                  >
                    <Icon className="size-4.25 shrink-0 text-muted-foreground" aria-hidden />
                    <span className="min-w-0 flex-1 truncate">{entry.label}</span>
                    <span className="text-xs text-subtle">{entry.hint}</span>
                    {i === active ? <CornerDownLeft className="size-3.5 text-subtle" aria-hidden /> : null}
                  </button>
                </li>
              );
            })}
          </ul>
        </DialogPrimitive.Popup>
      </DialogPrimitive.Portal>
    </DialogPrimitive.Root>
  );
}
