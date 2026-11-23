"use client";

import { Moon, Sun } from "lucide-react";
import { useTheme } from "next-themes";
import { Button } from "@/components/ui/button";
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";

/**
 * One-click light/dark switch, remembered by next-themes. Both icons render and CSS shows the
 * right one, so the server HTML never mismatches the stored theme.
 */
export function ThemeToggle({ className }: { className?: string }) {
  const { resolvedTheme, setTheme } = useTheme();
  return (
    <Tooltip>
      <TooltipTrigger
        render={
          <Button
            variant="ghost"
            size="icon"
            aria-label="Switch light / dark"
            onClick={() => setTheme(resolvedTheme === "dark" ? "light" : "dark")}
            className={className}
          />
        }
      >
        <Moon className="size-4.5 dark:hidden" />
        <Sun className="hidden size-4.5 dark:block" />
      </TooltipTrigger>
      <TooltipContent side="bottom">Switch light / dark</TooltipContent>
    </Tooltip>
  );
}
