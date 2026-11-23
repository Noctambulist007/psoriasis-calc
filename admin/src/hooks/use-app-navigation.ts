"use client";

import { usePathname } from "next/navigation";
import { useMemo } from "react";
import { BOTTOM_STOPS, NAVIGATION, type NavCategory, type NavModule } from "@/config/navigation";
import { can } from "@/lib/session";
import type { User } from "@/lib/types";

export interface AppDestination {
  key: string;
  label: string;
  icon: NavModule["icon"];
  route: string;
  active: boolean;
}

const matches = (pathname: string, route: string) =>
  route === "/" ? pathname === "/" : pathname === route || pathname.startsWith(`${route}/`);

/** Modules the user's role may open, which one is current, and the phone's bottom-bar stops. */
export function useAppNavigation(user: User | undefined) {
  // Static export uses trailing slashes (/users/); match on the bare path.
  const pathname = normalizePath(usePathname());

  return useMemo(() => {
    const categories: NavCategory[] = NAVIGATION.map((category) => ({
      ...category,
      modules: category.modules
        .filter((mod) => can(user, mod.access))
        .map((mod) => ({ ...mod, subs: mod.subs.filter((s) => can(user, s.access)) }))
        .map((mod) => ({ ...mod, route: mod.subs[0]?.route ?? mod.route })),
    })).filter((category) => category.modules.length > 0);

    const modules = categories.flatMap((c) => c.modules);

    // The sub-route with the longest matching prefix wins (so /reports/x beats /reports).
    let best: { module: NavModule; subKey?: string; length: number } | undefined;
    for (const mod of modules) {
      const candidates = [
        ...mod.subs.map((s) => ({ route: s.route, subKey: s.key })),
        { route: mod.route, subKey: undefined },
        ...(mod.match ?? []).map((route) => ({ route, subKey: undefined })),
        // Every module owns its first path segment (e.g. /reports/* for Reports).
        { route: `/${mod.route.split("/")[1]}`, subKey: undefined },
      ];
      for (const c of candidates) {
        if (c.route !== "/" && c.route.length > 1 && matches(pathname, c.route) && (!best || c.route.length > best.length)) {
          best = { module: mod, subKey: c.subKey, length: c.route.length };
        }
      }
    }
    if (!best && pathname === "/") {
      const home = modules.find((m) => m.key === "dashboard");
      if (home) best = { module: home, length: 1 };
    }
    // A detail page (/reports/123) keeps the module's first tab selected.
    const activeModule = best?.module;
    const activeSubKey = best?.subKey ?? (activeModule && pathname !== activeModule.route ? activeModule.subs[0]?.key : undefined);

    const destinations: AppDestination[] = BOTTOM_STOPS.map((key) => modules.find((m) => m.key === key))
      .filter((m): m is NavModule => !!m)
      .slice(0, 4)
      .map((m) => ({ key: m.key, label: m.key === "dashboard" ? "Home" : (m.short ?? m.label), icon: m.icon, route: m.route, active: activeModule?.key === m.key }));

    return {
      categories,
      modules,
      activeModule,
      activeSubKey,
      destinations,
      onDestination: destinations.some((d) => d.active),
    };
  }, [user, pathname]);
}

export function normalizePath(pathname: string | null) {
  const p = pathname ?? "/";
  return p.length > 1 ? p.replace(/\/+$/, "") : p;
}
