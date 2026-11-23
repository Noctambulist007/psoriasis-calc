"use client";

import {
  Activity,
  ArrowRight,
  ClipboardList,
  FileText,
  Globe2,
  KeyRound,
  Smartphone,
  Stethoscope,
  UserPlus,
  UsersRound,
  type LucideIcon,
} from "lucide-react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { Badge, Panel, ShareList } from "@/components/shared/misc";
import { Button } from "@/components/ui/button";
import { ErrorState } from "@/components/ui/error-state";
import { PageHeader } from "@/components/ui/page-header";
import { Skeleton } from "@/components/ui/skeleton";
import { useDashboard } from "@/lib/queries";
import { formatNumber, formatRelative } from "@/lib/format";
import { useMe } from "@/lib/session";
import { cn } from "@/lib/utils";
import { VISIT_LABEL, pasiBand, pasiTone } from "@/lib/vocab";

function greeting() {
  const hour = Number(new Date().toLocaleString("en-GB", { hour: "numeric", hour12: false, timeZone: "Asia/Dhaka" }));
  return hour < 12 ? "Good morning" : hour < 17 ? "Good afternoon" : "Good evening";
}

export default function DashboardPage() {
  const { data: me } = useMe();
  const router = useRouter();
  const dashboard = useDashboard();
  const s = dashboard.data;

  const today = new Date().toLocaleDateString("en-GB", { weekday: "long", day: "numeric", month: "short", year: "numeric", timeZone: "Asia/Dhaka" });

  const header = (
    <PageHeader
      title={`${greeting()}, ${me?.name.split(" ")[0] ?? ""}`}
      description={today}
      actions={
        <>
          <Button variant="outline" onClick={() => router.push("/doctor-codes/")}>
            <KeyRound /> Doctor codes
          </Button>
          <Button onClick={() => router.push("/users/?new=1")}>
            <UserPlus /> Register doctor
          </Button>
        </>
      }
    />
  );

  if (dashboard.error) {
    return (
      <>
        {header}
        <ErrorState description={dashboard.error.message} onRetry={() => void dashboard.refetch()} />
      </>
    );
  }

  const comorbidities = (s?.comorbidityDistribution ?? []).filter((c) => c.count > 0).sort((a, b) => b.count - a.count);

  return (
    <>
      {header}

      <section aria-label="Totals" className="grid grid-cols-2 overflow-hidden rounded-2xl border border-border bg-card lg:grid-cols-4">
        <Kpi icon={Stethoscope} label="Doctors" value={s ? formatNumber(s.doctorsCount) : null} href="/users/" />
        <Kpi icon={UsersRound} label="Patients" value={s ? formatNumber(s.patientsCount) : null} href="/patients/" />
        <Kpi icon={ClipboardList} label="Assessments" value={s ? formatNumber(s.assessmentsCount) : null} href="/assessments/" />
        <Kpi icon={FileText} label="Reports" value={s ? formatNumber(s.reportsCount) : null} href="/reports/" tone="success" />
      </section>

      <div className="grid gap-4 desk:gap-5 lg:grid-cols-5">
        <Panel title="Average scores" icon={Activity} className="lg:col-span-2" bodyClassName="p-0">
          {s ? (
            <dl className="grid grid-cols-3">
              <ScoreCell label="PASI" value={s.averages.pasiScore} hint={pasiBand(s.averages.pasiScore)} tone={pasiTone(s.averages.pasiScore)} />
              <ScoreCell label="BSA" value={s.averages.bsaTotal} hint="% of body" />
              <ScoreCell label="NAPSI" value={s.averages.napsiTotal} hint="nail score" />
            </dl>
          ) : (
            <div className="p-5">
              <Skeleton className="h-20 w-full" />
            </div>
          )}
        </Panel>

        <Panel
          title="Comorbidity screening"
          icon={Activity}
          className="lg:col-span-3"
          action={<span className="text-table text-muted-foreground phone:hidden">probable cases</span>}
        >
          {s ? <ShareList items={comorbidities.map((c) => ({ label: c.name, value: c.count }))} format={formatNumber} /> : <Skeleton className="h-40 w-full" />}
        </Panel>
      </div>

      <div className="grid gap-4 desk:gap-5 lg:grid-cols-3">
        <Panel
          title="Recent assessments"
          icon={ClipboardList}
          className="lg:col-span-2"
          bodyClassName="p-0"
          action={
            <Link href="/assessments/" className="flex items-center gap-1 text-table font-medium text-link hover:underline">
              All assessments <ArrowRight className="size-3.5" />
            </Link>
          }
        >
          {!s ? (
            <div className="p-5">
              <Skeleton className="h-48 w-full" />
            </div>
          ) : s.recentAssessments.length === 0 ? (
            <p className="px-5 py-10 text-center text-table text-muted-foreground">No assessments yet.</p>
          ) : (
            <ul>
              {s.recentAssessments.map((a) => (
                <li key={a.id} className="border-t border-border first:border-t-0">
                  <Link
                    href={`/assessments/?open=${a.id}`}
                    className="flex items-center gap-3 px-5 py-3 outline-none hover:bg-surface-hover focus-visible:bg-surface-hover active:bg-surface-active phone:px-4"
                  >
                    <div className="flex min-w-0 flex-1 flex-col gap-0.5">
                      <span className="truncate text-kv font-medium text-strong">{a.patient?.name ?? "Patient"}</span>
                      <span className="truncate text-xs text-muted-foreground">
                        {a.user?.name ?? "—"} · {VISIT_LABEL[a.visitType] ?? a.visitType} · {formatRelative(a.createdAt)}
                      </span>
                    </div>
                    <div className="flex flex-col items-end gap-1">
                      <span className="text-kv font-semibold text-strong tabular-nums">PASI {a.pasiScore.toFixed(1)}</span>
                      <Badge tone={pasiTone(a.pasiScore)}>{pasiBand(a.pasiScore)}</Badge>
                    </div>
                  </Link>
                </li>
              ))}
            </ul>
          )}
        </Panel>

        <div className="flex flex-col gap-4 desk:gap-5">
          <Panel
            title="Doctor codes"
            icon={KeyRound}
            action={
              <Link href="/doctor-codes/" className="text-table font-medium text-link hover:underline">
                Manage
              </Link>
            }
          >
            {s ? (
              <div className="flex flex-col gap-1">
                <span className="text-2xl font-semibold tracking-tight text-strong tabular-nums">
                  {formatNumber(s.usedDoctorCodes)} <span className="text-md font-medium text-muted-foreground">/ {formatNumber(s.totalDoctorCodes)}</span>
                </span>
                <span className="text-table text-muted-foreground">codes used by {formatNumber(s.totalDoctorsWithCode)} doctors</span>
              </div>
            ) : (
              <Skeleton className="h-12 w-full" />
            )}
          </Panel>

          <Panel
            title="Android release"
            icon={Smartphone}
            action={
              <Link href="/app-version/" className="text-table font-medium text-link hover:underline">
                Update
              </Link>
            }
          >
            {!s ? (
              <Skeleton className="h-12 w-full" />
            ) : s.appVersionConfig ? (
              <div className="flex flex-col gap-2">
                <div className="flex items-baseline justify-between gap-2">
                  <span className="text-2xl font-semibold tracking-tight text-strong tabular-nums">v{s.appVersionConfig.latestVersion}</span>
                  <Badge tone={s.appVersionConfig.forceUpdate ? "danger" : "success"}>{s.appVersionConfig.forceUpdate ? "Forced update" : "Optional update"}</Badge>
                </div>
                <span className="text-table text-muted-foreground tabular-nums">
                  Build {s.appVersionConfig.latestBuildNumber} · minimum v{s.appVersionConfig.minRequiredVersion} (build {s.appVersionConfig.minRequiredBuildNumber})
                </span>
              </div>
            ) : (
              <p className="text-table text-muted-foreground">No release policy yet.</p>
            )}
          </Panel>

          <Panel title="Public calculator" icon={Globe2} bodyClassName="p-0">
            {!s ? (
              <div className="p-5">
                <Skeleton className="h-24 w-full" />
              </div>
            ) : (
              <>
                <dl className="grid grid-cols-2 border-b border-border">
                  <div className="flex flex-col gap-1 border-r border-border px-5 py-3.5">
                    <dt className="text-table text-muted-foreground">Sessions</dt>
                    <dd className="text-md font-semibold text-strong tabular-nums">{formatNumber(s.guestSessionsCount)}</dd>
                  </div>
                  <div className="flex flex-col gap-1 px-5 py-3.5">
                    <dt className="text-table text-muted-foreground">Calculations</dt>
                    <dd className="text-md font-semibold text-strong tabular-nums">{formatNumber(s.guestCalculationsCount)}</dd>
                  </div>
                </dl>
                <ul>
                  {s.recentGuestSessions.slice(0, 5).map((g) => (
                    <li key={g.id} className="flex items-center justify-between gap-3 border-t border-border px-5 py-2.5 text-table first:border-t-0">
                      <span className="min-w-0 truncate text-strong">
                        {[g.geoLocation?.city, g.geoLocation?.country].filter(Boolean).join(", ") || g.ipAddress}
                        <span className="ml-1.5 text-muted-foreground">{g.deviceInfo?.platform ?? ""}</span>
                      </span>
                      <span className="shrink-0 text-xs text-muted-foreground">{formatRelative(g.lastActive)}</span>
                    </li>
                  ))}
                </ul>
              </>
            )}
          </Panel>
        </div>
      </div>
    </>
  );
}

function Kpi({ icon: Icon, label, value, href, tone = "neutral" }: { icon: LucideIcon; label: string; value: string | null; href: string; tone?: "neutral" | "success" }) {
  return (
    <Link
      href={href}
      className="flex min-w-0 flex-col gap-3 px-5 py-4.5 shadow-[inset_-1px_-1px_0_var(--border-subtle)] outline-none hover:bg-surface-hover focus-visible:bg-surface-hover active:bg-surface-active phone:px-4 phone:py-4"
    >
      <span className="flex min-w-0 items-center gap-2.5">
        <span aria-hidden className={cn("flex size-7 flex-none items-center justify-center rounded-lg", tone === "success" ? "bg-success/13 text-success" : "bg-primary/13 text-strong")}>
          <Icon className="size-3.75" />
        </span>
        <span className="truncate text-table text-muted-foreground">{label}</span>
      </span>
      {value === null ? (
        <Skeleton className="h-6 w-24" />
      ) : (
        <span className="text-lg leading-tight font-semibold tracking-tight text-strong tabular-nums xl:text-xl">{value}</span>
      )}
    </Link>
  );
}

function ScoreCell({ label, value, hint, tone }: { label: string; value: number; hint: string; tone?: "success" | "warning" | "danger" | "neutral" | "info" }) {
  return (
    <div className="flex flex-col gap-1 border-r border-border px-5 py-4 last:border-r-0 phone:px-4">
      <dt className="text-table text-muted-foreground">{label}</dt>
      <dd className="text-2xl font-semibold tracking-tight text-strong tabular-nums">{value.toFixed(1)}</dd>
      <span className={cn("text-xs", tone === "danger" ? "text-danger" : tone === "warning" ? "text-warning" : tone === "success" ? "text-success" : "text-muted-foreground")}>{hint}</span>
    </div>
  );
}
