"use client";

import { PanelLeft, Search, UserPlus } from "lucide-react";
import Link from "next/link";
import { Button } from "@/components/ui/button";
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";
import type { User } from "@/lib/types";
import { AccountMenu } from "./account-menu";
import { ThemeToggle } from "./theme-toggle";

/**
 * Desktop floating top bar: sidebar toggle, the search trigger with its ⌘K hint, Register doctor,
 * the theme switch and the account.
 */
export function Topbar({
  me,
  menuExpanded,
  onMenuClick,
  onSearch,
}: {
  me: User;
  menuExpanded: boolean;
  onMenuClick: () => void;
  onSearch: () => void;
}) {
  return (
    <header className="relative z-30 flex h-14 w-full items-center justify-between gap-2 rounded-2xl border border-border/80 bg-card/90 px-4 shadow-xs backdrop-blur-md dark:border-border/60 dark:bg-card/95">
      <div className="flex min-w-0 items-center gap-3">
        <Tooltip>
          <TooltipTrigger
            render={
              <Button
                variant="ghost"
                size="icon-sm"
                className="size-8 rounded-lg text-strong hover:bg-accent"
                aria-label="Show or hide the menu"
                aria-expanded={menuExpanded}
                onClick={onMenuClick}
              />
            }
          >
            <PanelLeft className="size-4.5" />
          </TooltipTrigger>
          <TooltipContent side="bottom" sideOffset={8}>
            Show or hide the menu
          </TooltipContent>
        </Tooltip>

        <button
          type="button"
          onClick={onSearch}
          aria-label="Search"
          aria-keyshortcuts="Meta+K Control+K /"
          className="group flex h-8 w-60 items-center justify-between gap-2.5 rounded-lg border border-input bg-surface-sunken/60 px-3 text-left text-sm text-muted-foreground transition-colors outline-none hover:border-border-strong hover:bg-surface-sunken hover:text-strong focus-visible:shadow-focus lg:w-80"
        >
          <span className="flex min-w-0 items-center gap-2 truncate">
            <Search className="size-4 shrink-0 text-muted-foreground group-hover:text-strong" aria-hidden />
            <span className="truncate text-sm">Search pages…</span>
          </span>
          <kbd className="rounded-md border border-input bg-card px-1.5 py-0.5 font-sans text-2xs font-medium text-muted-foreground group-hover:text-strong">⌘K</kbd>
        </button>
      </div>

      <div className="flex flex-none items-center gap-1.5">
        <Tooltip>
          <TooltipTrigger
            render={
              <Link
                href="/users/?new=1"
                aria-label="Register doctor"
                className="inline-flex size-8 items-center justify-center rounded-lg text-strong transition-colors outline-none hover:bg-accent focus-visible:shadow-focus"
              />
            }
          >
            <UserPlus className="size-4.5" />
          </TooltipTrigger>
          <TooltipContent side="bottom" sideOffset={8}>
            Register doctor
          </TooltipContent>
        </Tooltip>
        <ThemeToggle className="size-8 rounded-lg text-muted-foreground hover:bg-accent hover:text-strong" />
        <div className="ml-1 border-l border-border pl-1">
          <AccountMenu me={me} />
        </div>
      </div>
    </header>
  );
}
