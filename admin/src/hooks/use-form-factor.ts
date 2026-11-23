import { useMediaQuery } from "@/hooks/use-media-query";

/**
 * The form factors of globals.css (`phone:`, `tablet:`, `app:`, `desk:`) for JavaScript. Keep these
 * queries the same as the custom variants there. Prefer the CSS variants for layout, so the server
 * renders the right chrome; use the hook only for behaviour (a sheet instead of a menu, cards
 * instead of a table).
 */
export const PHONE_QUERY = "(max-width: 767.98px)";
/** Phone or tablet: the app layout. */
export const APP_QUERY =
  "(max-width: 1023.98px), (max-width: 1366px) and (hover: none) and (pointer: coarse)";

export type FormFactor = "phone" | "tablet" | "desktop";

/** "desktop" on the server and during hydration. */
export function useFormFactor(): FormFactor {
  const phone = useMediaQuery(PHONE_QUERY);
  const app = useMediaQuery(APP_QUERY);
  if (phone) return "phone";
  return app ? "tablet" : "desktop";
}

export function useIsPhone(): boolean {
  return useMediaQuery(PHONE_QUERY);
}
