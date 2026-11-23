"use client";

import { useQueryClient } from "@tanstack/react-query";
import { usePathname, useRouter } from "next/navigation";
import { useCallback, useEffect, useRef, useState, type ReactNode, type UIEvent } from "react";
import { Button } from "@/components/ui/button";
import { ErrorState } from "@/components/ui/error-state";
import { Sheet, SheetContent, SheetTitle } from "@/components/ui/sheet";
import { normalizePath, useAppNavigation } from "@/hooks/use-app-navigation";
import { useFormFactor } from "@/hooks/use-form-factor";
import { usePullToRefresh } from "@/hooks/use-pull-to-refresh";
import { ApiError, signOutAndRedirect, tokens } from "@/lib/api";
import { can, useMe } from "@/lib/session";
import { cn } from "@/lib/utils";
import { AppBar } from "./app-bar";
import { BottomNav, ModuleTabs, MoreSheet, NavRail } from "./app-nav";
import { AppSidebar } from "./app-sidebar";
import { CommandMenu } from "./command-menu";
import { PullIndicator } from "./pull-indicator";
import { ShellSkeleton } from "./shell-skeleton";
import { Topbar } from "./topbar";

let inAppNavigations = 0;

function isTypingTarget(target: EventTarget | null): boolean {
  if (!(target instanceof HTMLElement)) return false;
  return target.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(target.tagName);
}

/**
 * The signed-in layout, cloned from the Mill Studio shell. Which chrome shows is decided in CSS
 * (`desk:`, `tablet:`, `phone:`), so the server renders the right one:
 * - Desktop: floating sidebar (264px, or a 72px icon rail), floating top bar, content up to 1440px.
 * - Tablet: navigation rail, top app bar and module tabs; the menu opens the module drawer.
 * - Phone: top app bar, module tabs, bottom navigation bar with "More", the page's primary action
 *   as a floating button, and pull-to-refresh.
 */
export function AppShell({ children }: { children: ReactNode }) {
  const { data: me, isLoading, error, refetch } = useMe();
  const formFactor = useFormFactor();
  const isDesktop = formFactor === "desktop";
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [moreOpen, setMoreOpen] = useState(false);
  const [paletteOpen, setPaletteOpen] = useState(false);
  const scrollRef = useRef<HTMLDivElement>(null);
  const queryClient = useQueryClient();
  const router = useRouter();
  const pathname = normalizePath(usePathname());

  const [scroll, setScroll] = useState({ pathname, scrolled: false, heading: "" });
  if (scroll.pathname !== pathname) setScroll({ pathname, scrolled: false, heading: "" });

  const refresh = useCallback(() => queryClient.refetchQueries({ type: "active" }), [queryClient]);
  const pull = usePullToRefresh(scrollRef, refresh, !isDesktop && me !== undefined);

  useEffect(() => {
    inAppNavigations += 1;
    scrollRef.current?.scrollTo({ top: 0 });
  }, [pathname]);

  useEffect(() => {
    try {
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setSidebarOpen(localStorage.getItem("pac-admin:sidebar") !== "rail");
    } catch {
      /* keep default */
    }
  }, []);

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      const commandK = (event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "k";
      const slash = event.key === "/" && !isTypingTarget(event.target);
      if (!commandK && !slash) return;
      event.preventDefault();
      setPaletteOpen(true);
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, []);

  // Unknown (null) during the static prerender and hydration, so both render the skeleton.
  const [hasToken, setHasToken] = useState<boolean | null>(null);
  useEffect(() => {
    const signedIn = !!tokens.access;
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setHasToken(signedIn);
    if (!signedIn) signOutAndRedirect();
  }, []);

  const navigation = useAppNavigation(me);

  if (!me) {
    if (isLoading || hasToken !== true) return <ShellSkeleton label="Loading PAC Easy Admin" />;
    // A 401 already sent the browser to /login (lib/api.ts); keep the skeleton up meanwhile.
    if (error instanceof ApiError && error.isAuth) return <ShellSkeleton label="Signing you in again" />;
    return (
      <div className="flex h-dvh flex-col items-center justify-center gap-2 bg-background p-4">
        <ErrorState title="We couldn't open the admin panel" description={error?.message} onRetry={() => void refetch()} />
        <Button variant="ghost" onClick={() => signOutAndRedirect()}>
          Sign in with another account
        </Button>
      </div>
    );
  }

  if (!can(me)) {
    return (
      <div className="flex h-dvh flex-col items-center justify-center gap-2 bg-background p-4">
        <ErrorState
          title="Administrators only"
          description={`${me.name} is a doctor account. Sign in with an administrator account to use the admin panel.`}
        />
        <Button variant="ghost" onClick={() => signOutAndRedirect()}>
          Sign in with another account
        </Button>
      </div>
    );
  }

  const toggleSidebar = () => {
    const next = !sidebarOpen;
    setSidebarOpen(next);
    try {
      localStorage.setItem("pac-admin:sidebar", next ? "pinned" : "rail");
    } catch {
      /* not remembered */
    }
  };

  const onContentScroll = (event: UIEvent<HTMLDivElement>) => {
    if (isDesktop) return;
    const scroller = event.currentTarget;
    const heading = scroller.querySelector("h1");
    const headingHidden = heading !== null && heading.getBoundingClientRect().bottom < scroller.getBoundingClientRect().top + 8;
    setScroll({ pathname, scrolled: scroller.scrollTop > 0, heading: headingHidden ? (heading.textContent ?? "") : "" });
  };

  const { activeModule, activeSubKey, destinations, categories, onDestination, modules } = navigation;
  const activeSubRoute = activeModule?.subs.find((s) => s.key === activeSubKey)?.route;
  const atTopLevel =
    pathname === "/" || pathname === activeSubRoute || modules.some((m) => pathname === m.route || m.subs.some((s) => s.route === pathname));
  const goBack = () => {
    if (inAppNavigations > 1) router.back();
    else router.push(activeSubRoute ?? activeModule?.route ?? "/");
  };
  const sectionTitle = pathname === "/" ? "PAC Easy" : (activeModule?.label ?? "");

  return (
    <div className="flex h-dvh overflow-hidden bg-background desk:gap-4 desk:bg-surface-sunken/40 desk:p-4 desk:dark:bg-background">
      <a
        href="#main"
        className="sr-only z-50 rounded-md bg-card px-3 py-2 text-sm text-strong focus:not-sr-only focus:fixed focus:top-2 focus:left-2 focus:shadow-focus"
      >
        Skip to content
      </a>

      <NavRail destinations={destinations} onMenu={() => setDrawerOpen(true)} className="hidden tablet:flex" />

      <div className={cn("relative hidden flex-none transition-all duration-200 ease-standard desk:block", sidebarOpen ? "w-66" : "w-18")}>
        <aside
          aria-label="Main menu"
          className={cn(
            "flex h-full flex-col overflow-hidden rounded-2xl border border-border/80 bg-card shadow-xs transition-all duration-200 ease-standard dark:border-border/60",
            sidebarOpen ? "w-66" : "w-18",
          )}
        >
          <AppSidebar me={me} rail={!sidebarOpen} onExpandRail={toggleSidebar} />
        </aside>
      </div>

      <Sheet open={drawerOpen && !isDesktop} onOpenChange={setDrawerOpen}>
        <SheetContent
          side="left"
          showCloseButton={false}
          className="gap-0 rounded-r-3xl bg-background p-0 pt-safe pb-safe data-[side=left]:w-72 data-[side=left]:border-r-0"
        >
          <SheetTitle className="sr-only">Main menu</SheetTitle>
          <AppSidebar me={me} onNavigate={() => setDrawerOpen(false)} />
        </SheetContent>
      </Sheet>

      <div className="flex min-w-0 flex-1 flex-col overflow-hidden desk:gap-4">
        <div className="hidden flex-none desk:block">
          <Topbar me={me} menuExpanded={sidebarOpen} onMenuClick={toggleSidebar} onSearch={() => setPaletteOpen(true)} />
        </div>

        <AppBar
          me={me}
          title={scroll.heading || sectionTitle}
          onBack={atTopLevel ? undefined : goBack}
          scrolled={scroll.scrolled}
          onSearch={() => setPaletteOpen(true)}
          className="desk:hidden"
        />
        <ModuleTabs module={activeModule} activeSubKey={activeSubKey} className="desk:hidden" />

        <main id="main" tabIndex={-1} className="relative isolate flex min-h-0 min-w-0 flex-1 flex-col overflow-hidden outline-none">
          {isDesktop ? null : <PullIndicator {...pull} />}
          <div ref={scrollRef} onScroll={onContentScroll} className="scrollbar-none min-h-0 flex-1 overflow-y-auto overscroll-y-contain">
            <div className="mx-auto flex w-full max-w-360 min-w-0 flex-col gap-4 px-4 pt-4 pb-6 phone:pb-28 tablet:px-6 tablet:pt-5 desk:gap-5 desk:p-0">
              {children}
            </div>
          </div>
        </main>

        <BottomNav destinations={destinations} moreActive={!onDestination} moreOpen={moreOpen} onMore={() => setMoreOpen(true)} className="hidden phone:block" />
      </div>

      <MoreSheet open={moreOpen && formFactor === "phone"} onOpenChange={setMoreOpen} categories={categories} activeModuleKey={activeModule?.key} />
      <CommandMenu me={me} open={paletteOpen} onOpenChange={setPaletteOpen} />
    </div>
  );
}
