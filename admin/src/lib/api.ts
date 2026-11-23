/**
 * Browser API client for the PAC Easy backend. The admin is a static export, so it calls the API
 * directly with the bearer token kept in localStorage. A 401 triggers one shared refresh; if that
 * fails the session is cleared and the browser goes to /login.
 */

export class ApiError extends Error {
  constructor(
    public status: number,
    message: string,
    public fields: string[] = [],
  ) {
    super(message);
    this.name = "ApiError";
  }
  get isAuth() {
    return this.status === 401;
  }
  get isForbidden() {
    return this.status === 403;
  }
}

const KEYS = { access: "accessToken", refresh: "refreshToken" } as const;

function defaultApiBase() {
  if (process.env.NEXT_PUBLIC_API_URL) return process.env.NEXT_PUBLIC_API_URL.replace(/\/$/, "");
  if (typeof window !== "undefined" && /^(localhost|127\.0\.0\.1)$/.test(window.location.hostname)) {
    return `http://${window.location.hostname}:3001/api/v1`;
  }
  return "https://api.paceasy.xyz/api/v1";
}

export const API_BASE = defaultApiBase();
/** Origin that serves uploaded files (`/res/assets/...`). */
export const ASSET_BASE = (process.env.NEXT_PUBLIC_BACKEND_URL || API_BASE.replace(/\/api\/v1$/, "")).replace(/\/$/, "");

export function assetUrl(path: string | null | undefined) {
  if (!path) return "";
  if (/^https?:\/\//.test(path)) return path;
  return `${ASSET_BASE}${path.startsWith("/") ? path : `/${path}`}`;
}

export const tokens = {
  get access() {
    return read(KEYS.access);
  },
  get refresh() {
    return read(KEYS.refresh);
  },
  set(access: string, refresh?: string) {
    write(KEYS.access, access);
    if (refresh) write(KEYS.refresh, refresh);
  },
  clear() {
    for (const k of [KEYS.access, KEYS.refresh, "user"]) {
      try {
        localStorage.removeItem(k);
      } catch {
        /* storage blocked */
      }
    }
  },
};

function read(key: string) {
  try {
    return localStorage.getItem(key);
  } catch {
    return null;
  }
}
function write(key: string, value: string) {
  try {
    localStorage.setItem(key, value);
  } catch {
    /* storage blocked */
  }
}

/** Turns class-validator messages ("phone must be ...") into sentences people can act on. */
function humanize(msg: string) {
  const s = msg.trim();
  return s.charAt(0).toUpperCase() + s.slice(1).replace(/\.$/, "") + ".";
}

type Query = Record<string, string | number | boolean | null | undefined>;

export function qs(query?: Query) {
  if (!query) return "";
  const p = new URLSearchParams();
  for (const [k, v] of Object.entries(query)) if (v !== undefined && v !== null && v !== "") p.set(k, String(v));
  const s = p.toString();
  return s ? `?${s}` : "";
}

let refreshing: Promise<boolean> | null = null;

/** One refresh at a time: parallel 401s all wait on the same request. */
function refreshSession(): Promise<boolean> {
  const refresh = tokens.refresh;
  if (!refresh) return Promise.resolve(false);
  refreshing ??= fetch(`${API_BASE}/auth/refresh`, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ refreshToken: refresh }),
  })
    .then(async (res) => {
      if (!res.ok) return false;
      const data = (await res.json()) as { accessToken?: string; refreshToken?: string };
      if (!data.accessToken) return false;
      tokens.set(data.accessToken, data.refreshToken);
      return true;
    })
    .catch(() => false)
    .finally(() => {
      refreshing = null;
    });
  return refreshing;
}

export function signOutAndRedirect() {
  tokens.clear();
  if (typeof window !== "undefined" && !window.location.pathname.startsWith("/login")) {
    const next = encodeURIComponent(window.location.pathname + window.location.search);
    // Outside React (fetch layer), so a full navigation; it also resets all session state.
    // eslint-disable-next-line @next/next/no-location-assign-relative-destination
    window.location.assign(`/login/?next=${next}`);
  }
}

type Body = unknown | FormData;

async function send(path: string, method: string, body: Body | undefined, retried = false): Promise<Response> {
  const headers: Record<string, string> = {};
  const access = tokens.access;
  if (access) headers.authorization = `Bearer ${access}`;
  const isForm = typeof FormData !== "undefined" && body instanceof FormData;
  if (body !== undefined && !isForm) headers["content-type"] = "application/json";

  let res: Response;
  try {
    res = await fetch(`${API_BASE}/${path.replace(/^\//, "")}`, {
      method,
      headers,
      body: body === undefined ? undefined : isForm ? (body as FormData) : JSON.stringify(body),
    });
  } catch {
    throw new ApiError(0, "You seem to be offline. Check your connection and try again.");
  }

  if (res.status === 401 && !retried && !path.startsWith("auth/login")) {
    if (await refreshSession()) return send(path, method, body, true);
    signOutAndRedirect();
  }
  return res;
}

async function request<T>(path: string, method = "GET", body?: Body): Promise<T> {
  const res = await send(path, method, body);
  const text = await res.text();
  const data = text ? safeJson(text) : null;
  if (!res.ok) throw toError(res.status, data);
  return data as T;
}

function toError(status: number, data: unknown) {
  const raw = (data as { message?: string | string[] } | null)?.message;
  const list = Array.isArray(raw) ? raw : raw ? [raw] : [];
  const message =
    list.length > 0
      ? list.map(humanize).join(" ")
      : status === 429
        ? "Too many attempts. Wait a minute and try again."
        : status === 403
          ? "Only administrators can do this."
          : status >= 500
            ? "Something went wrong on the server. Try again in a moment."
            : `Request failed (${status}).`;
  return new ApiError(status, message, list);
}

function safeJson(t: string) {
  try {
    return JSON.parse(t);
  } catch {
    return null;
  }
}

export const api = {
  get: <T>(path: string, query?: Query) => request<T>(path + qs(query)),
  post: <T>(path: string, body: unknown = {}) => request<T>(path, "POST", body),
  patch: <T>(path: string, body: unknown) => request<T>(path, "PATCH", body),
  put: <T>(path: string, body: unknown) => request<T>(path, "PUT", body),
  del: <T>(path: string) => request<T>(path, "DELETE"),
  upload: <T>(path: string, file: File) => {
    const form = new FormData();
    form.append("file", file);
    return request<T>(path, "POST", form);
  },
};

/** Downloads a PDF the backend renders (reports) with the auth header, then saves it. */
export async function downloadPdf(path: string, filename: string) {
  const res = await send(path, "GET", undefined);
  if (!res.ok) throw toError(res.status, safeJson(await res.text()));
  const blob = await res.blob();
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

/** Saves a base64 PDF returned inline (POST /reports/generate). */
export function saveBase64Pdf(base64: string, filename: string) {
  const bytes = Uint8Array.from(atob(base64), (c) => c.charCodeAt(0));
  const url = URL.createObjectURL(new Blob([bytes], { type: "application/pdf" }));
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}
