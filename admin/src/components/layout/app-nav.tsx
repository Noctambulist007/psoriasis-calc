"use client";

import { LayoutGrid, Menu, UserPlus, type LucideIcon } from "lucide-react";
import Link from "next/link";
import { useLayoutEffect, useRef, type ReactNode } from "react";
import { Sheet, SheetContent, SheetTitle } from "@/components/ui/sheet";
import type { NavCategory, NavModule } from "@/config/navigation";
import type { AppDestination } from "@/hooks/use-app-navigation";
import { cn } from "@/lib/utils";

/**
 * The current module's screens as a swipeable tab strip under the app bar (Android scrollable
 * tabs). The current tab is underlined and kept in view. Hidden when the module has one screen.
 */
export function ModuleTabs({ module, activeSubKey, className }: { module: NavModule | undefined; activeSubKey: string | undefined; className?: string }) {
  const stripRef = useRef<HTMLUListElement>(null);

  useLayoutEffect(() => {
    const strip = stripRef.current;
    const current = strip?.querySelector<HTMLElement>('[aria-current="page"]');
    if (!strip || !current) return;
    strip.scrollLeft = current.offsetLeft - (strip.clientWidth - current.offsetWidth) / 2;
  }, [activeSubKey, module?.key]);

  if (!module || module.subs.length < 2) return null;

  return (
    <nav aria-label={module.label} className={cn("flex-none border-b border-border bg-background select-none", className)}>
      <ul ref={stripRef} className="scrollbar-none flex overflow-x-auto px-2 tablet:px-4">
        {module.subs.map((s) => {
          const active = s.key === activeSubKey;
          return (
            <li key={s.key} className="flex shrink-0">
              <Link
                href={s.route}
                aria-current={active ? "page" : undefined}
                className={cn(
                  "relative flex h-12 items-center px-3.5 text-sm whitespace-nowrap transition-colors duration-150 outline-none focus-visible:shadow-focus active:bg-surface-active",
                  active ? "font-semibold text-strong" : "font-medium text-muted-foreground",
                )}
              >
                {s.label}
                {active ? <span aria-hidden className="absolute inset-x-3 bottom-0 h-0.75 rounded-t-sm bg-primary" /> : null}
              </Link>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}

/** Icon in a 56×32 pill (filled when active) over a one-line label; shared with the tablet rail. */
function StopContent({ icon: Icon, label, active }: { icon: LucideIcon; label: string; active: boolean }) {
  return (
    <>
      <span
        aria-hidden
        className={cn(
          "flex h-8 w-14 items-center justify-center rounded-pill transition-colors duration-150 ease-standard group-focus-visible/stop:shadow-focus",
          active ? "bg-primary text-primary-foreground" : "text-muted-foreground group-active/stop:bg-surface-active",
        )}
      >
        <Icon className="size-5" />
      </span>
      <span className={cn("max-w-full truncate px-1 text-2xs leading-tight", active ? "font-semibold text-strong" : "font-medium text-muted-foreground")}>
        {label}
      </span>
    </>
  );
}

const stopClass = "group/stop flex min-w-0 flex-1 flex-col items-center justify-center gap-1 outline-none";

/** The phone's bottom navigation bar: up to four top-level stops and "More". */
export function BottomNav({
  destinations,
  moreActive,
  moreOpen,
  onMore,
  className,
}: {
  destinations: readonly AppDestination[];
  moreActive: boolean;
  moreOpen: boolean;
  onMore: () => void;
  className?: string;
}) {
  return (
    <nav aria-label="App navigation" className={cn("flex-none border-t border-border bg-card pb-safe select-none", className)}>
      <ul className="flex h-nav-bar items-stretch px-1">
        {destinations.map((d) => (
          <li key={d.key} className="flex min-w-0 flex-1">
            <Link href={d.route} aria-current={d.active ? "page" : undefined} className={stopClass}>
              <StopContent icon={d.icon} label={d.label} active={d.active} />
            </Link>
          </li>
        ))}
        <li className="flex min-w-0 flex-1">
          <button type="button" onClick={onMore} aria-expanded={moreOpen} aria-haspopup="dialog" aria-current={moreActive ? "page" : undefined} className={stopClass}>
            <StopContent icon={LayoutGrid} label="More" active={moreActive || moreOpen} />
          </button>
        </li>
      </ul>
    </nav>
  );
}

/** The tablet navigation rail: the menu, Register doctor and the top-level stops. */
export function NavRail({ destinations, onMenu, className }: { destinations: readonly AppDestination[]; onMenu: () => void; className?: string }) {
  return (
    <nav aria-label="App navigation" className={cn("w-nav-rail flex-none flex-col items-center gap-3 border-r border-border bg-card pt-safe pb-safe pl-safe select-none", className)}>
      <button
        type="button"
        onClick={onMenu}
        aria-label="Menu"
        className="mt-3 flex size-12 items-center justify-center rounded-full text-strong outline-none hover:bg-surface-hover focus-visible:shadow-focus"
      >
        <Menu className="size-5.5" />
      </button>
      <Link
        href="/users/?new=1"
        aria-label="Register doctor"
        className="flex size-14 items-center justify-center rounded-2xl bg-primary text-primary-foreground shadow-sm outline-none focus-visible:shadow-focus"
      >
        <UserPlus className="size-6" />
      </Link>
      <ul className="mt-4 flex w-full flex-col gap-3">
        {destinations.map((d) => (
          <li key={d.key} className="flex">
            <Link href={d.route} aria-current={d.active ? "page" : undefined} className={cn(stopClass, "py-1")}>
              <StopContent icon={d.icon} label={d.label} active={d.active} />
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );
}

/**
 * The phone's "More" bottom sheet, like an Android app drawer: Register doctor, then every module the
 * role may open as a grid of tiles grouped by workflow.
 */
export function MoreSheet({
  open,
  onOpenChange,
  categories,
  activeModuleKey,
}: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  categories: readonly NavCategory[];
  activeModuleKey: string | undefined;
}) {
  const close = () => onOpenChange(false);
  return (
    <Sheet open={open} onOpenChange={onOpenChange}>
      <SheetContent side="bottom" showCloseButton={false} className="max-h-5/6 gap-0 rounded-t-3xl bg-surface-raised p-0 pb-safe data-[side=bottom]:border-t-0">
        <div className="flex flex-none flex-col items-center gap-3 px-5 pt-2.5 pb-1">
          <span aria-hidden className="h-1 w-8 rounded-pill bg-border-strong" />
          <SheetTitle className="self-start text-lg font-semibold text-strong">Main menu</SheetTitle>
        </div>
        <div className="flex min-h-0 flex-col gap-5 overflow-y-auto overscroll-contain pt-2 pb-5">
          <Section title="Create">
            <ul className="scrollbar-none flex gap-1 overflow-x-auto px-3">
              <li className="flex">
                <Tile href="/users/?new=1" icon={UserPlus} label="Register doctor" onClick={close} />
              </li>
            </ul>
          </Section>
          {categories.map((category) => (
            <Section key={category.key} title={category.label}>
              <ul className="grid grid-cols-4 gap-y-2 px-3">
                {category.modules.map((m) => (
                  <li key={m.key} className="flex">
                    <Tile href={m.route} icon={m.icon} label={m.label} active={m.key === activeModuleKey} onClick={close} />
                  </li>
                ))}
              </ul>
            </Section>
          ))}
        </div>
      </SheetContent>
    </Sheet>
  );
}

function Section({ title, children }: { title: string; children: ReactNode }) {
  return (
    <section className="flex flex-col gap-2">
      <h2 className="px-5 text-2xs font-semibold tracking-wider text-muted-foreground uppercase">{title}</h2>
      {children}
    </section>
  );
}

function Tile({ href, icon: Icon, label, active = false, onClick }: { href: string; icon: LucideIcon; label: string; active?: boolean; onClick: () => void }) {
  return (
    <Link
      href={href}
      onClick={onClick}
      aria-current={active ? "page" : undefined}
      className="group/tile flex w-20 min-w-0 flex-1 flex-col items-center gap-1.5 rounded-xl px-1 py-2 text-center outline-none focus-visible:shadow-focus"
    >
      <span
        aria-hidden
        className={cn(
          "flex size-12 items-center justify-center rounded-2xl border transition-colors duration-150",
          active ? "border-transparent bg-primary text-primary-foreground" : "border-border bg-card text-strong group-active/tile:bg-surface-active",
        )}
      >
        <Icon className="size-5" />
      </span>
      <span className={cn("line-clamp-2 text-xs leading-tight", active ? "font-semibold text-strong" : "text-body")}>{label}</span>
    </Link>
  );
}
