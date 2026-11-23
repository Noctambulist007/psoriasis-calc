/**
 * Display formatting: lakh-grouped numbers, dates shown in Asia/Dhaka, tabular figures in the UI.
 */
const TZ = "Asia/Dhaka";

const numFmt = new Intl.NumberFormat("en-IN", { maximumFractionDigits: 3 });



export function formatNumber(value: number | string | null | undefined) {
  return numFmt.format(Number(value ?? 0));
}

/** "25 Oct 2026" for a Dhaka calendar date (YYYY-MM-DD) or an ISO timestamp. */
export function formatDate(value: string | null | undefined) {
  if (!value) return "—";
  const d = /^\d{4}-\d{2}-\d{2}$/.test(value) ? new Date(`${value}T00:00:00+06:00`) : new Date(value);
  return d.toLocaleDateString("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: TZ });
}

/** "25 Oct 2026, 3:24 PM" in Dhaka time. */
export function formatDateTime(value: string | null | undefined) {
  if (!value) return "—";
  return new Date(value).toLocaleString("en-GB", {
    day: "numeric",
    month: "short",
    year: "numeric",
    hour: "numeric",
    minute: "2-digit",
    hour12: true,
    timeZone: TZ,
  });
}


/** "2 hours ago", "3 days ago". */
export function formatRelative(value: string | null | undefined) {
  if (!value) return "—";
  const diff = (Date.now() - new Date(value).getTime()) / 1000;
  const rtf = new Intl.RelativeTimeFormat("en", { numeric: "auto" });
  if (Math.abs(diff) < 60) return "just now";
  if (Math.abs(diff) < 3600) return rtf.format(-Math.round(diff / 60), "minute");
  if (Math.abs(diff) < 86400) return rtf.format(-Math.round(diff / 3600), "hour");
  if (Math.abs(diff) < 30 * 86400) return rtf.format(-Math.round(diff / 86400), "day");
  return formatDate(value);
}





export function initials(name: string | null | undefined) {
  const parts = (name ?? "").trim().split(/\s+/).filter(Boolean);
  return ((parts[0]?.[0] ?? "") + (parts.length > 1 ? parts[parts.length - 1][0] : "")).toUpperCase() || "?";
}
