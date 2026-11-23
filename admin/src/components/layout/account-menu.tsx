"use client";

import { useQueryClient } from "@tanstack/react-query";
import { ExternalLink, LogOut, Moon, Sun, X, type LucideIcon } from "lucide-react";
import { useTheme } from "next-themes";
import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";
import { tokens } from "@/lib/api";
import { initials } from "@/lib/format";
import type { User } from "@/lib/types";
import { cn } from "@/lib/utils";

export function UserAvatar({ name, className }: { name: string; className?: string }) {
  return (
    <span
      aria-hidden
      className={cn("flex shrink-0 items-center justify-center rounded-full bg-surface-inverse text-xs font-semibold text-on-inverse", className)}
    >
      {initials(name)}
    </span>
  );
}

/** The avatar button and the account card: the user, their role, the theme switch and Sign out. */
export function AccountMenu({ me }: { me: User }) {
  const queryClient = useQueryClient();
  const { resolvedTheme, setTheme } = useTheme();
  const [open, setOpen] = useState(false);

  const logout = () => {
    tokens.clear();
    queryClient.clear();
    // Full reload on purpose: drops every cached query and in-memory state of the old session.
    // eslint-disable-next-line @next/next/no-location-assign-relative-destination
    window.location.assign("/login/");
  };

  return (
    <Popover open={open} onOpenChange={setOpen}>
      <Tooltip>
        <TooltipTrigger
          render={
            <PopoverTrigger
              aria-label="Account"
              className="flex size-10 shrink-0 items-center justify-center rounded-full outline-none hover:bg-surface-hover focus-visible:shadow-focus"
            />
          }
        >
          <UserAvatar name={me.name} className="size-8" />
        </TooltipTrigger>
        <TooltipContent side="bottom" sideOffset={8}>
          {me.name}
        </TooltipContent>
      </Tooltip>
      <PopoverContent
        align="end"
        sideOffset={8}
        aria-label="Account"
        className="max-h-(--available-height) w-88 max-w-(--available-width) gap-2 overflow-y-auto rounded-4xl bg-surface-sunken p-3 shadow-md ring-0 *:shrink-0"
      >
        <div className="flex items-center justify-between gap-2 pt-1 pr-1 pl-3">
          <span className="truncate text-table text-muted-foreground">{me.email ?? me.phone}</span>
          <Button variant="ghost" size="icon" className="size-9" aria-label="Close" onClick={() => setOpen(false)}>
            <X className="size-4.25" aria-hidden />
          </Button>
        </div>

        <div className="flex flex-col items-center gap-1.5 pt-2 pb-3 text-center">
          <UserAvatar name={me.name} className="size-18 text-2xl" />
          <span className="text-xl font-medium text-strong">Hi, {me.name.split(" ")[0]}!</span>
          <span className="text-table text-muted-foreground">{me.role === "ADMIN" ? "System administrator" : "Doctor"}</span>
        </div>

        <div className="flex flex-col overflow-hidden rounded-3xl bg-card">
          <Row
            icon={resolvedTheme === "dark" ? Sun : Moon}
            label={resolvedTheme === "dark" ? "Light mode" : "Dark mode"}
            onClick={() => setTheme(resolvedTheme === "dark" ? "light" : "dark")}
          />
          <Row icon={ExternalLink} label="Privacy policy" onClick={() => window.open("/privacy-policy/", "_blank", "noopener")} />
        </div>

        <div className="flex flex-col overflow-hidden rounded-3xl bg-card">
          <Row icon={LogOut} label="Sign out" onClick={logout} />
        </div>
      </PopoverContent>
    </Popover>
  );
}

function Row({ icon: Icon, label, onClick, disabled }: { icon: LucideIcon; label: string; onClick: () => void; disabled?: boolean }) {
  return (
    <button
      type="button"
      onClick={onClick}
      disabled={disabled}
      className="flex h-13 items-center gap-4 px-5 text-left text-kv font-medium text-strong outline-none not-last:border-b not-last:border-border hover:bg-surface-hover focus-visible:bg-surface-hover active:bg-surface-active disabled:opacity-60"
    >
      <Icon className="size-4.5 text-muted-foreground" aria-hidden />
      {label}
    </button>
  );
}
