"use client";

import { useQueryClient } from "@tanstack/react-query";
import {
  AlertCircle,
  ChevronLeft,
  ChevronRight,
  Eye,
  EyeOff,
  Loader2,
  Stethoscope,
} from "lucide-react";
import Image from "next/image";
import { useSearchParams } from "next/navigation";
import { useCallback, useEffect, useState, type FormEvent } from "react";
import { api, tokens } from "@/lib/api";
import type { User } from "@/lib/types";
import { cn } from "@/lib/utils";

/** Only same-site paths are followed after sign-in. */
function safeNext(next: string | null) {
  return next && next.startsWith("/") && !next.startsWith("//") && !next.startsWith("/login")
    ? next
    : "/";
}

interface FeatureSlide {
  id: string;
  category: string;
  title: string;
  tagline: string;
  badge: string;
  headline: string;
  description: string;
  renderVisual: () => React.ReactNode;
}

const SLIDES: readonly FeatureSlide[] = [
  {
    id: "clinical_scores",
    category: "Clinical Analytics",
    title: "Severity Index",
    tagline: "Multi-Milestone Matrix",
    badge: "16-Week Protocol",
    headline: "Automated Clinical Severity Index",
    description:
      "Instant precision scoring for PASI (0–72), BSA (0–100%), and NAPSI nail matrix assessment with 16-week milestone tracking.",
    renderVisual: () => (
      <div
        className="flex h-36 w-full flex-col justify-between rounded-xl p-3.5 text-left border"
        style={{
          backgroundColor: "#f8fafc",
          borderColor: "#e2e8f0",
        }}
      >
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2">
            <span
              className="size-2 rounded-full animate-pulse"
              style={{ backgroundColor: "#0284c7" }}
            />
            <span
              className="text-[11px] font-bold tracking-wider uppercase"
              style={{ color: "#475569" }}
            >
              Clinical Matrix
            </span>
          </div>
          <span
            className="rounded-full px-2 py-0.5 text-[11px] font-semibold border shadow-xs"
            style={{
              backgroundColor: "#f0f9ff",
              color: "#0369a1",
              borderColor: "#bae6fd",
            }}
          >
            16-Week Protocol
          </span>
        </div>

        <div className="my-auto text-center">
          <p className="text-[11px] font-medium" style={{ color: "#64748b" }}>
            Average Baseline PASI
          </p>
          <div
            className="text-3xl font-extrabold tracking-tight tabular-nums"
            style={{ color: "#0f172a" }}
          >
            14.8{" "}
            <span className="text-xs font-bold" style={{ color: "#94a3b8" }}>
              PASI
            </span>
          </div>
          <p className="mt-1 text-[11px] font-semibold" style={{ color: "#0284c7" }}>
            ✓ Sub-second scoring • Validated medical engine
          </p>
        </div>

        <div
          className="flex items-center justify-between border-t pt-2 text-[11px]"
          style={{ borderTopColor: "#e2e8f0", color: "#64748b" }}
        >
          <span>4 Regions Monitored</span>
          <span className="font-bold" style={{ color: "#0f172a" }}>
            Head · Arms · Trunk · Legs
          </span>
        </div>
      </div>
    ),
  },
  {
    id: "patient_registry",
    category: "Patient Registry",
    title: "Doctor & Patient Hub",
    tagline: "Clinical Records",
    badge: "< 1s PDF Dispatch",
    headline: "Complete Patient & Doctor Registry",
    description:
      "Secure doctor portal managing patient visit timelines, lesion photography progression, and automated clinical PDF report exports.",
    renderVisual: () => (
      <div
        className="flex h-36 w-full flex-col justify-between rounded-xl p-3.5 text-left border"
        style={{
          backgroundColor: "#f8fafc",
          borderColor: "#e2e8f0",
        }}
      >
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2">
            <span
              className="size-2 rounded-full animate-pulse"
              style={{ backgroundColor: "#2563eb" }}
            />
            <span
              className="text-[11px] font-bold tracking-wider uppercase"
              style={{ color: "#475569" }}
            >
              Active Registry
            </span>
          </div>
          <span
            className="rounded-full px-2 py-0.5 text-[11px] font-semibold border shadow-xs"
            style={{
              backgroundColor: "#eff6ff",
              color: "#1d4ed8",
              borderColor: "#bfdbfe",
            }}
          >
            &lt; 1s PDF Dispatch
          </span>
        </div>

        <div className="my-auto text-center">
          <p className="text-[11px] font-medium" style={{ color: "#64748b" }}>
            Active Patient Records
          </p>
          <div
            className="text-3xl font-extrabold tracking-tight tabular-nums"
            style={{ color: "#0f172a" }}
          >
            248{" "}
            <span className="text-xs font-bold" style={{ color: "#94a3b8" }}>
              PATIENTS
            </span>
          </div>
          <p className="mt-1 text-[11px] font-semibold" style={{ color: "#2563eb" }}>
            ✓ Automated clinical PDF report active
          </p>
        </div>

        <div
          className="flex items-center justify-between border-t pt-2 text-[11px]"
          style={{ borderTopColor: "#e2e8f0", color: "#64748b" }}
        >
          <span>Visit Milestones</span>
          <span className="font-bold" style={{ color: "#0f172a" }}>
            W0 · W4 · W8 · W12 · W16
          </span>
        </div>
      </div>
    ),
  },
  {
    id: "comorbidity",
    category: "Decision Engine",
    title: "Comorbidity Screening",
    tagline: "Spanish Psoriasis Protocol",
    badge: "Grade A+ Accuracy",
    headline: "Smart Comorbidity Risk Evaluation",
    description:
      "Automated decision tree screening for Psoriatic Arthritis, Cardiovascular Risk, HTA, Metabolic Syndrome, and Depression / Anxiety.",
    renderVisual: () => (
      <div
        className="flex h-36 w-full flex-col justify-between rounded-xl p-3.5 text-left border"
        style={{
          backgroundColor: "#f8fafc",
          borderColor: "#e2e8f0",
        }}
      >
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2">
            <span
              className="size-2 rounded-full"
              style={{ backgroundColor: "#10b981" }}
            />
            <span
              className="text-[11px] font-bold tracking-wider uppercase"
              style={{ color: "#475569" }}
            >
              Comorbidity Engine
            </span>
          </div>
          <span
            className="rounded-full px-2 py-0.5 text-[11px] font-semibold border shadow-xs"
            style={{
              backgroundColor: "#ecfdf5",
              color: "#047857",
              borderColor: "#a7f3d0",
            }}
          >
            Grade A+
          </span>
        </div>

        <div className="my-auto space-y-1.5 px-1">
          <div
            className="flex items-center justify-between text-xs font-medium"
            style={{ color: "#475569" }}
          >
            <span>Diagnostic Protocol Index</span>
            <span className="font-extrabold text-sm" style={{ color: "#0f172a" }}>
              99.4%
            </span>
          </div>
          <div
            className="h-2 w-full overflow-hidden rounded-full"
            style={{ backgroundColor: "#e2e8f0" }}
          >
            <div
              className="h-full rounded-full"
              style={{ width: "99.4%", backgroundColor: "#10b981" }}
            />
          </div>
          <p className="text-center text-[10px] font-medium" style={{ color: "#64748b" }}>
            Arthritis • Obesity • HTA • Dyslipidemia
          </p>
        </div>

        <div
          className="flex items-center justify-between border-t pt-2 text-[11px]"
          style={{ borderTopColor: "#e2e8f0", color: "#64748b" }}
        >
          <span>Decision Tree Rules</span>
          <span className="font-bold" style={{ color: "#047857" }}>
            Passed All ✓
          </span>
        </div>
      </div>
    ),
  },
] as const;

export function LoginForm() {
  const params = useSearchParams();
  const queryClient = useQueryClient();
  const [identifier, setIdentifier] = useState("");
  const [password, setPassword] = useState("");
  const [show, setShow] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);
  const [activeSlide, setActiveSlide] = useState(0);
  const [isPaused, setIsPaused] = useState(false);

  // Auto-advance carousel every 5s unless hovered
  useEffect(() => {
    if (isPaused) return;
    const timer = setInterval(() => {
      setActiveSlide((prev) => (prev + 1) % SLIDES.length);
    }, 5000);
    return () => clearInterval(timer);
  }, [isPaused]);

  const nextSlide = useCallback(() => {
    setActiveSlide((prev) => (prev + 1) % SLIDES.length);
  }, []);

  const prevSlide = useCallback(() => {
    setActiveSlide((prev) => (prev - 1 + SLIDES.length) % SLIDES.length);
  }, []);

  const prevIdx = (activeSlide - 1 + SLIDES.length) % SLIDES.length;
  const nextIdx = (activeSlide + 1) % SLIDES.length;

  const current = SLIDES[activeSlide] ?? SLIDES[0];
  const prevCard = SLIDES[prevIdx] ?? SLIDES[0];
  const nextCard = SLIDES[nextIdx] ?? SLIDES[0];

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    if (!identifier.trim() || !password) return;
    setError(null);
    setPending(true);
    try {
      const res = await api.post<{ accessToken: string; refreshToken: string; user: User }>(
        "auth/login",
        {
          phoneOrEmail: identifier.trim(),
          password,
        },
      );
      if (res.user.role !== "ADMIN") {
        setError("This is a doctor account. Only administrators can use the admin panel.");
        setPending(false);
        return;
      }
      tokens.set(res.accessToken, res.refreshToken);
      queryClient.clear();
      window.location.assign(safeNext(params.get("next")));
    } catch (err) {
      setError((err as Error).message || "Couldn't sign in. Please check your credentials.");
      setPassword("");
      setPending(false);
    }
  };

  return (
    <div className="relative flex min-h-dvh w-full overflow-hidden bg-background font-sans select-none">
      {/* Left Column: Psoriasis Calc Luxury Clinical Navy-Teal + Grid Texture */}
      <div
        className="relative hidden h-dvh flex-col justify-between overflow-hidden p-8 md:flex md:w-1/2 lg:p-12 xl:w-7/12"
        onMouseEnter={() => setIsPaused(true)}
        onMouseLeave={() => setIsPaused(false)}
      >
        {/* Psoriasis Calc Clinical Deep Navy Base with Cyan & Teal Glows */}
        <div
          className="absolute inset-0 z-0 pointer-events-none"
          style={{
            background:
              "radial-gradient(90% 120% at 10% 0%, rgb(2 132 199 / 0.65) 0%, transparent 55%), radial-gradient(60% 90% at 100% 100%, rgb(3 105 161 / 0.8) 0%, transparent 60%), #070e1b",
          }}
        />

        {/* 44px Grid Texture Overlay */}
        <div
          aria-hidden
          className="pointer-events-none absolute inset-0 z-0"
          style={{
            backgroundImage:
              "linear-gradient(to right, rgb(255 255 255 / 0.08) 1px, transparent 1px), linear-gradient(to bottom, rgb(255 255 255 / 0.08) 1px, transparent 1px)",
            backgroundSize: "44px 44px",
          }}
        />

        {/* Ambient backdrop glows */}
        <div className="pointer-events-none absolute -top-24 -left-24 size-96 rounded-full bg-[#0284c7]/25 blur-3xl z-0" />
        <div className="pointer-events-none absolute -right-24 -bottom-24 size-96 rounded-full bg-[#0369a1]/35 blur-3xl z-0" />

        {/* Floating subtle ambient points */}
        <div className="pointer-events-none absolute inset-0 overflow-hidden z-0">
          <div className="absolute top-12 left-10 size-3 animate-pulse rounded-full bg-[#38bdf8]/85 shadow-[0_0_12px_#38bdf8]" />
          <div className="absolute top-24 right-16 size-4 rounded-full bg-white/70 shadow-[0_0_12px_rgba(255,255,255,0.7)]" />
          <div className="absolute top-1/2 left-8 size-2.5 rounded-full bg-[#34d399]/80 shadow-[0_0_10px_#34d399]" />
          <div className="absolute bottom-36 left-16 size-3 rounded-full bg-amber-400/85" />
          <div className="absolute right-12 bottom-28 size-3 rounded-full bg-white/70" />
          <div className="absolute top-1/3 right-10 size-2.5 rounded-full bg-sky-300/85" />
        </div>

        {/* Top spacer */}
        <div className="relative z-10 h-6" />

        {/* Card Fan Carousel Display: Clean, spacious, high-contrast pure white cards */}
        <div className="relative z-10 my-auto flex w-full flex-col items-center justify-center py-6">
          <div className="relative flex h-84 w-full max-w-sm items-center justify-center sm:max-w-md">
            {/* Previous Card (Left tilted -8deg) */}
            <div
              onClick={prevSlide}
              role="button"
              tabIndex={0}
              aria-label="Previous feature"
              className="absolute left-0 z-10 w-64 -translate-x-6 scale-90 -rotate-8 cursor-pointer rounded-2xl p-4 transition-all duration-500 ease-out hover:opacity-100 sm:w-68 sm:-translate-x-10 opacity-75 select-none"
              style={{
                backgroundColor: "#ffffff",
                color: "#0f172a",
                border: "1px solid #e2e8f0",
                boxShadow: "0 12px 24px -4px rgba(0, 0, 0, 0.35)",
              }}
            >
              {prevCard.renderVisual()}
              <div className="mt-3 flex items-center justify-between text-left">
                <div>
                  <p className="text-xs font-extrabold" style={{ color: "#0f172a" }}>
                    {prevCard.title}
                  </p>
                  <p className="text-[11px] font-medium" style={{ color: "#64748b" }}>
                    {prevCard.tagline}
                  </p>
                </div>
                <span
                  className="rounded-full px-2 py-0.5 text-[10px] font-bold border"
                  style={{
                    backgroundColor: "#f1f5f9",
                    color: "#334155",
                    borderColor: "#e2e8f0",
                  }}
                >
                  {prevCard.badge}
                </span>
              </div>
            </div>

            {/* Active Card (Center elevated) */}
            <div
              className="relative z-20 w-72 rounded-2xl p-4 transition-all duration-500 ease-out sm:w-80 select-none scale-105"
              style={{
                backgroundColor: "#ffffff",
                color: "#0f172a",
                border: "1px solid #e2e8f0",
                boxShadow: "0 20px 35px -5px rgba(0, 0, 0, 0.45), 0 0 0 1px rgba(255, 255, 255, 0.2)",
              }}
            >
              {current.renderVisual()}
              <div className="mt-3.5 flex items-center justify-between text-left">
                <div>
                  <p className="text-sm font-extrabold" style={{ color: "#0f172a" }}>
                    {current.title}
                  </p>
                  <p className="text-xs font-medium" style={{ color: "#64748b" }}>
                    {current.tagline}
                  </p>
                </div>
                <span
                  className="rounded-full px-2.5 py-1 text-xs font-bold border"
                  style={{
                    backgroundColor: "#f0f9ff",
                    color: "#0369a1",
                    borderColor: "#bae6fd",
                  }}
                >
                  {current.badge}
                </span>
              </div>
            </div>

            {/* Next Card (Right tilted +8deg) */}
            <div
              onClick={nextSlide}
              role="button"
              tabIndex={0}
              aria-label="Next feature"
              className="absolute right-0 z-10 w-64 translate-x-6 scale-90 rotate-8 cursor-pointer rounded-2xl p-4 transition-all duration-500 ease-out hover:opacity-100 sm:w-68 sm:translate-x-10 opacity-75 select-none"
              style={{
                backgroundColor: "#ffffff",
                color: "#0f172a",
                border: "1px solid #e2e8f0",
                boxShadow: "0 12px 24px -4px rgba(0, 0, 0, 0.35)",
              }}
            >
              {nextCard.renderVisual()}
              <div className="mt-3 flex items-center justify-between text-left">
                <div>
                  <p className="text-xs font-extrabold" style={{ color: "#0f172a" }}>
                    {nextCard.title}
                  </p>
                  <p className="text-[11px] font-medium" style={{ color: "#64748b" }}>
                    {nextCard.tagline}
                  </p>
                </div>
                <span
                  className="rounded-full px-2 py-0.5 text-[10px] font-bold border"
                  style={{
                    backgroundColor: "#f1f5f9",
                    color: "#334155",
                    borderColor: "#e2e8f0",
                  }}
                >
                  {nextCard.badge}
                </span>
              </div>
            </div>
          </div>

          {/* Carousel Arrows & Indicator Dots */}
          <div className="mt-8 flex items-center gap-3">
            <button
              type="button"
              onClick={prevSlide}
              aria-label="Previous slide"
              className="flex size-7 items-center justify-center rounded-full transition hover:scale-105 active:scale-95 cursor-pointer"
              style={{
                backgroundColor: "rgba(255, 255, 255, 0.22)",
                color: "#ffffff",
                backdropFilter: "blur(8px)",
              }}
            >
              <ChevronLeft className="size-4" />
            </button>

            {/* Indicator Dots */}
            <div className="flex items-center gap-1.5">
              {SLIDES.map((s, idx) => (
                <button
                  key={s.id}
                  type="button"
                  onClick={() => setActiveSlide(idx)}
                  aria-label={`Go to slide ${idx + 1}`}
                  className="h-1.5 rounded-full transition-all duration-300 cursor-pointer"
                  style={{
                    width: activeSlide === idx ? "24px" : "6px",
                    backgroundColor:
                      activeSlide === idx ? "#ffffff" : "rgba(255, 255, 255, 0.45)",
                  }}
                />
              ))}
            </div>

            <button
              type="button"
              onClick={nextSlide}
              aria-label="Next slide"
              className="flex size-7 items-center justify-center rounded-full transition hover:scale-105 active:scale-95 cursor-pointer"
              style={{
                backgroundColor: "rgba(255, 255, 255, 0.22)",
                color: "#ffffff",
                backdropFilter: "blur(8px)",
              }}
            >
              <ChevronRight className="size-4" />
            </button>
          </div>
        </div>

        {/* Bottom Headline & Description: Pure crisp white, high contrast */}
        <div className="relative z-10 pb-6 text-center sm:text-left">
          <div className="max-w-xl">
            <span
              className="font-mono text-xs font-bold tracking-wider"
              style={{ color: "#38bdf8" }}
            >
              {"{ "}{current.category}{" }"}
            </span>
            <h2
              className="mt-2 text-2xl sm:text-3xl font-extrabold tracking-tight drop-shadow-md"
              style={{ color: "#ffffff" }}
            >
              {current.headline}
            </h2>
            <p
              className="mt-2 text-xs sm:text-sm leading-relaxed max-w-lg font-medium"
              style={{ color: "rgba(255, 255, 255, 0.92)" }}
            >
              {current.description}
            </p>
          </div>
        </div>
      </div>

      {/* Right Column: Clean Modern Sign-In Card */}
      <div className="flex min-h-dvh w-full flex-col items-center justify-between overflow-y-auto bg-surface-page p-4 sm:p-6 md:w-1/2 xl:w-5/12">
        {/* Top Spacer / Mobile Brand Bar */}
        <div className="w-full">
          <div className="flex items-center gap-2 md:hidden">
            <div
              className="flex size-8 items-center justify-center rounded-lg text-xs font-bold text-white shadow-xs"
              style={{ backgroundColor: "#0284c7" }}
            >
              PE
            </div>
            <span className="text-sm font-bold text-strong">PAC Easy</span>
          </div>
        </div>

        {/* Centered Compact Card Container */}
        <div className="my-auto flex w-full justify-center py-6">
          <div
            className="w-full max-w-[400px] rounded-2xl border border-border bg-card p-6 sm:p-8"
            style={{
              boxShadow: "0 4px 20px -2px rgba(0, 0, 0, 0.08)",
            }}
          >
            {/* Logo & Clinical Brand Icon */}
            <div className="flex flex-col items-center text-center">
              <div className="mb-4 flex items-center justify-center">
                <div
                  className="flex size-12 items-center justify-center rounded-2xl shadow-md transition-transform duration-300 hover:scale-105"
                  style={{
                    background: "linear-gradient(135deg, #0284c7 0%, #0369a1 100%)",
                  }}
                >
                  <Stethoscope className="size-6 text-white" />
                </div>
              </div>

              {/* Heading */}
              <h1 className="text-xl font-bold tracking-tight text-strong">
                Welcome to PAC Easy
              </h1>

              {/* Subtitle */}
              <p className="mt-1 text-xs text-muted-foreground">
                Sign in to manage doctors, patients, and clinical reports
              </p>
            </div>

            {/* Sign-in Form */}
            <form onSubmit={submit} className="mt-6 flex flex-col gap-4" noValidate>
              {error ? (
                <div
                  role="alert"
                  className="flex items-start gap-2 rounded-xl bg-danger-subtle px-3 py-2 text-xs text-danger border border-danger/20"
                >
                  <AlertCircle className="mt-0.5 size-4 shrink-0" />
                  <span>{error}</span>
                </div>
              ) : null}

              {/* Username or email */}
              <div className="flex flex-col gap-1.5">
                <label
                  htmlFor="identifier"
                  className="text-xs font-semibold text-strong"
                >
                  Username or email
                </label>
                <input
                  id="identifier"
                  type="text"
                  autoComplete="username"
                  placeholder="admin@example.com"
                  autoFocus
                  required
                  value={identifier}
                  onChange={(e) => setIdentifier(e.target.value)}
                  className="h-10 w-full rounded-xl border border-slate-300 dark:border-border bg-card px-3 text-sm text-strong placeholder:text-muted-foreground focus:border-[#0284c7] focus:ring-2 focus:ring-[#0284c7]/20 outline-none transition-all shadow-2xs"
                />
              </div>

              {/* Password */}
              <div className="flex flex-col gap-1.5">
                <label
                  htmlFor="password"
                  className="text-xs font-semibold text-strong"
                >
                  Password
                </label>
                <div className="relative">
                  <input
                    id="password"
                    type={show ? "text" : "password"}
                    autoComplete="current-password"
                    placeholder="Enter your Password"
                    required
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    className="h-10 w-full rounded-xl border border-slate-300 dark:border-border bg-card px-3 pr-10 text-sm text-strong placeholder:text-muted-foreground focus:border-[#0284c7] focus:ring-2 focus:ring-[#0284c7]/20 outline-none transition-all shadow-2xs"
                  />
                  <button
                    type="button"
                    onClick={() => setShow((s) => !s)}
                    aria-label={show ? "Hide password" : "Show password"}
                    className="absolute top-1/2 right-2 flex size-7 -translate-y-1/2 items-center justify-center rounded-lg text-muted-foreground hover:text-strong transition-colors cursor-pointer"
                  >
                    {show ? <EyeOff className="size-4" /> : <Eye className="size-4" />}
                  </button>
                </div>
              </div>

              {/* Primary Psoriasis Calc Blue Sign In Button */}
              <button
                type="submit"
                disabled={pending}
                className="mt-2 flex h-10 w-full items-center justify-center rounded-xl text-sm font-semibold text-white transition-all duration-150 active:scale-[0.99] disabled:opacity-60 shadow-md cursor-pointer hover:brightness-105 active:brightness-95"
                style={{
                  backgroundColor: "#0284c7",
                }}
              >
                {pending ? (
                  <span className="flex items-center gap-2">
                    <Loader2 className="size-4 animate-spin text-white" />
                    <span>Signing in…</span>
                  </span>
                ) : (
                  <span>Sign in</span>
                )}
              </button>
            </form>
          </div>
        </div>

        {/* Footer */}
        <p className="py-2 text-center text-xs text-muted-foreground">
          © {new Date().getFullYear()} PAC Easy • Clinical Psoriasis Assessment Platform
        </p>
      </div>
    </div>
  );
}
