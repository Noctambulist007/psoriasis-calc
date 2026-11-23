import { clsx, type ClassValue } from "clsx";
import { extendTailwindMerge } from "tailwind-merge";

/**
 * Class merging that knows the Vela font-size tokens which don't look like Tailwind sizes.
 * Without this, `text-control` would be read as a text colour and drop `text-strong`.
 */
const twMerge = extendTailwindMerge({
  extend: {
    classGroups: {
      "font-size": [{ text: ["control-sm", "badge", "control", "table-head", "table", "kv", "2xs", "md"] }],
    },
  },
});

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}
