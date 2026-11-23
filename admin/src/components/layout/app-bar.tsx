"use client";

import { ArrowLeft, Search } from "lucide-react";
import Link from "next/link";
import type { ReactNode } from "react";
import { Button } from "@/components/ui/button";
import type { User } from "@/lib/types";
import { cn } from "@/lib/utils";
import { AccountMenu } from "./account-menu";
import { BrandMark } from "./brand";
import { ThemeToggle } from "./theme-toggle";

/**
 * The top app bar on phones and tablets (Android small top app bar). Leading: Back on a page below
 * a menu item, otherwise the app mark. Title: the section, or the page's own heading once it has
 * scrolled under the bar. A hairline appears under it once the content scrolls.
 */
export function AppBar({
  me,
  title,
  onBack,
  scrolled,
  onSearch,
  className,
}: {
  me: User;
  title: string;
  onBack?: () => void;
  scrolled: boolean;
  onSearch: () => void;
  className?: string;
}) {
  return (
    <header
      className={cn(
        "relative z-30 flex-none border-b bg-background pt-safe transition-colors duration-150 select-none",
        scrolled ? "border-border" : "border-transparent",
        className,
      )}
    >
      <div className="flex h-app-bar items-center gap-1 pr-1 pl-1 tablet:h-16 tablet:pr-3 tablet:pl-2">
        {onBack ? (
          <BarAction label="Back" onClick={onBack}>
            <ArrowLeft className="size-5.5" />
          </BarAction>
        ) : (
          <Link href="/" aria-label="PAC Easy Admin" className="ml-2 flex shrink-0 rounded-lg outline-none focus-visible:shadow-focus tablet:hidden">
            <BrandMark className="size-8 text-xs" />
          </Link>
        )}

        <span key={title} className="min-w-0 flex-1 animate-in truncate pl-2 text-lg font-semibold tracking-tight text-strong duration-200 fade-in-0">
          {title}
        </span>

        <BarAction label="Search" onClick={onSearch}>
          <Search className="size-5" />
        </BarAction>
        <ThemeToggle className="shrink-0 rounded-full text-strong [&_svg]:size-5!" />
        <AccountMenu me={me} />
      </div>
    </header>
  );
}

function BarAction({ label, onClick, children }: { label: string; onClick: () => void; children: ReactNode }) {
  return (
    <Button variant="ghost" size="icon" aria-label={label} onClick={onClick} className="shrink-0 rounded-full text-strong">
      {children}
    </Button>
  );
}
