"use client";

import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { ThemeProvider, useTheme } from "next-themes";
import { useEffect, useState, type ReactNode } from "react";
import { Toaster } from "@/components/ui/sonner";
import { TooltipProvider } from "@/components/ui/tooltip";
import { ApiError } from "@/lib/api";

/**
 * Query cache, theme (Vela flips with <html data-theme="dark">; light first, dark is a
 * remembered one-click switch), tooltips and toasts.
 */
export function AppProviders({ children }: { children: ReactNode }) {
  const [client] = useState(
    () =>
      new QueryClient({
        defaultOptions: {
          queries: {
            staleTime: 30_000,
            refetchOnWindowFocus: true,
            retry: (count, error) => !(error instanceof ApiError && error.status >= 400 && error.status < 500) && count < 2,
          },
        },
      }),
  );

  return (
    <QueryClientProvider client={client}>
      <ThemeProvider attribute="data-theme" defaultTheme="light" enableSystem={false} disableTransitionOnChange>
        <TooltipProvider>
          {children}
          <Toaster position="top-center" />
          <ThemeColorSync />
        </TooltipProvider>
      </ThemeProvider>
    </QueryClientProvider>
  );
}

/** Keeps the browser's theme colour (Android status bar) the same as the page background. */
function ThemeColorSync() {
  const { resolvedTheme } = useTheme();
  useEffect(() => {
    const frame = requestAnimationFrame(() => {
      const meta = document.querySelector('meta[name="theme-color"]');
      meta?.setAttribute("content", getComputedStyle(document.body).backgroundColor);
    });
    return () => cancelAnimationFrame(frame);
  }, [resolvedTheme]);
  return null;
}
