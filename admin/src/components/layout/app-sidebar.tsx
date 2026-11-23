"use client";

import { ChevronDown, ChevronRight, ExternalLink, type LucideIcon } from "lucide-react";
import Link from "next/link";
import { useEffect, useState, type ReactElement } from "react";
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";
import { useAppNavigation } from "@/hooks/use-app-navigation";
import { cn } from "@/lib/utils";
import type { User } from "@/lib/types";
import { BrandMark } from "./brand";

const STORAGE_KEY = "pac-admin:expanded";

function readExpanded(): Record<string, boolean> {
  try {
    return JSON.parse(localStorage.getItem(STORAGE_KEY) ?? "{}");
  } catch {
    return {};
  }
}

/**
 * Module navigation: every module the role may open, grouped by workflow, each expanding to its
 * screens on a tree line. `rail` renders the 72px icon rail (labels hidden, tooltips on hover).
 * Expanded modules are remembered in this browser.
 */
export function AppSidebar({
  me,
  rail = false,
  onNavigate,
  onExpandRail,
}: {
  me: User;
  rail?: boolean;
  onNavigate?: () => void;
  onExpandRail?: () => void;
}) {
  const { categories, activeModule, activeSubKey } = useAppNavigation(me);
  const [expanded, setExpanded] = useState<Record<string, boolean>>({});

  useEffect(() => {
    // Read the remembered state after hydration so server and client HTML match.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setExpanded(readExpanded());
  }, []);

  const toggle = (key: string, open: boolean) => {
    const next = { ...expanded, [key]: open };
    setExpanded(next);
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(next));
    } catch {
      /* private mode: just don't remember */
    }
  };

  return (
    <div className="flex h-full flex-col overflow-hidden">
      <div className={cn("flex h-16 flex-none items-center border-b border-border/40", rail ? "justify-center px-2" : "gap-3 px-4")}>
        <Link href="/" onClick={onNavigate} className="flex items-center gap-3 rounded-lg outline-none focus-visible:shadow-focus">
          <BrandMark className="size-9 rounded-xl text-sm" />
          {!rail ? (
            <div className="flex min-w-0 flex-col text-left">
              <span className="truncate text-base font-semibold tracking-tight text-strong">PAC Easy</span>
              <span className="truncate text-2xs font-medium text-muted-foreground">Admin console</span>
            </div>
          ) : null}
        </Link>
      </div>

      <nav aria-label="Main menu" className="scrollbar-none flex min-h-0 flex-1 flex-col gap-px overflow-x-hidden overflow-y-auto px-2 pt-2.5 pb-3">
        {categories.map((category, catIndex) => (
          <div key={category.key} className="flex flex-col">
            {!rail ? (
              <div
                className={cn(
                  "px-3 pb-1 text-2xs font-semibold tracking-wider text-muted-foreground uppercase select-none",
                  catIndex > 0 ? "pt-3.5" : "pt-1",
                )}
              >
                {category.label}
              </div>
            ) : catIndex > 0 ? (
              <div className="mx-2 my-2 h-px bg-border/40" />
            ) : null}
            <div className="flex flex-col gap-px">
              {category.modules.map((module) => {
                const hasSubs = module.subs.length > 1;
                const isActive = activeModule?.key === module.key;
                const open = !rail && hasSubs && (expanded[module.key] ?? isActive);
                const className = itemClass({ rail, isActive, pill: !hasSubs || rail });
                const content = <ItemContent icon={module.icon} label={module.label} rail={rail} chevron={hasSubs ? (open ? "down" : "right") : null} />;

                const trigger = hasSubs && !rail ? (
                  <button type="button" className={className} aria-expanded={open} onClick={() => toggle(module.key, !open)}>
                    {content}
                  </button>
                ) : hasSubs && rail ? (
                  <button
                    type="button"
                    className={className}
                    aria-current={isActive ? "page" : undefined}
                    onClick={() => {
                      toggle(module.key, true);
                      onExpandRail?.();
                    }}
                  >
                    {content}
                  </button>
                ) : (
                  <Link href={module.route} className={className} aria-current={isActive ? "page" : undefined} onClick={onNavigate}>
                    {content}
                  </Link>
                );

                return (
                  <div key={module.key} className="flex flex-col">
                    <RailTooltip rail={rail} label={module.label}>
                      {trigger}
                    </RailTooltip>
                    {open ? (
                      <ul className="mt-0.5 mb-2 ml-5.5 flex flex-col pb-0.5">
                        {module.subs.map((s, index) => {
                          const subActive = activeSubKey === s.key;
                          const last = index === module.subs.length - 1;
                          return (
                            <li key={s.key} className="relative py-px pl-5">
                              <span aria-hidden className="absolute top-0 left-0 h-1/2 w-3.5 rounded-bl-lg border-b-2 border-l-2 border-input" />
                              {last ? null : <span aria-hidden className="absolute top-1/2 bottom-0 left-0 border-l-2 border-input" />}
                              <Link
                                href={s.route}
                                onClick={onNavigate}
                                aria-current={subActive ? "page" : undefined}
                                className={cn(
                                  "flex min-h-8.5 w-full items-center rounded-lg px-2.5 py-1.5 text-table leading-snug transition-colors outline-none focus-visible:shadow-focus",
                                  subActive ? "bg-primary-subtle font-semibold text-primary" : "text-muted-foreground hover:bg-surface-hover hover:text-strong",
                                )}
                              >
                                {s.label}
                              </Link>
                            </li>
                          );
                        })}
                      </ul>
                    ) : null}
                  </div>
                );
              })}
            </div>
          </div>
        ))}
      </nav>

      <div className={cn("border-t border-border/60 p-2", rail && "px-1.5")}>
        <RailTooltip rail={rail} label="Open PAC Easy website">
          <a href={process.env.NEXT_PUBLIC_SITE_URL ?? "https://paceasy.xyz"} target="_blank" rel="noreferrer" className={itemClass({ rail, isActive: false, pill: true })}>
            <ItemContent icon={ExternalLink} label="Open PAC Easy website" rail={rail} chevron={null} />
          </a>
        </RailTooltip>
      </div>
    </div>
  );
}

function itemClass({ rail, isActive, pill }: { rail: boolean; isActive: boolean; pill: boolean }) {
  return cn(
    "flex h-10 w-full shrink-0 items-center gap-2.5 rounded-pill text-left text-kv transition-colors outline-none focus-visible:shadow-focus",
    rail ? "justify-center" : "px-3.5",
    isActive ? "font-semibold text-primary" : "font-medium text-body hover:bg-surface-hover",
    isActive && pill && "bg-primary-subtle",
    isActive && !pill && "hover:bg-surface-hover",
  );
}

function ItemContent({ icon: Icon, label, rail, chevron }: { icon: LucideIcon; label: string; rail: boolean; chevron: "down" | "right" | null }) {
  if (rail) {
    return (
      <>
        <Icon className="size-4.25 shrink-0" aria-hidden />
        <span className="sr-only">{label}</span>
      </>
    );
  }
  return (
    <>
      <Icon className="size-4.25 shrink-0" aria-hidden />
      <span className="min-w-0 flex-1 truncate">{label}</span>
      {chevron === "down" ? (
        <ChevronDown className="size-3.5 shrink-0 text-subtle" aria-hidden />
      ) : chevron === "right" ? (
        <ChevronRight className="size-3.5 shrink-0 text-subtle" aria-hidden />
      ) : null}
    </>
  );
}

function RailTooltip({ rail, label, children }: { rail: boolean; label: string; children: ReactElement }) {
  if (!rail) return children;
  return (
    <Tooltip>
      <TooltipTrigger render={children} />
      <TooltipContent side="right">{label}</TooltipContent>
    </Tooltip>
  );
}
