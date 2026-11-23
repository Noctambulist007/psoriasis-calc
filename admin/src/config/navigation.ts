import {
  BookOpen,
  ClipboardList,
  FileText,
  Images,
  KeyRound,
  LayoutDashboard,
  type LucideIcon,
  Megaphone,
  Newspaper,
  Smartphone,
  Stethoscope,
  Activity,
  UsersRound,
} from "lucide-react";
import type { Access } from "@/lib/session";

export interface NavSub {
  key: string;
  label: string;
  route: string;
  access: Access;
}

export interface NavModule {
  key: string;
  label: string;
  /** Short label for the phone's bottom bar and the tablet rail. */
  short?: string;
  icon: LucideIcon;
  route: string;
  access: Access;
  /** Extra path prefixes that belong to this module (detail pages). */
  match?: string[];
  subs: NavSub[];
}

export interface NavCategory {
  key: string;
  label: string;
  modules: NavModule[];
}

const mod = (key: string, label: string, icon: LucideIcon, route: string, short?: string): NavModule => ({ key, label, short, icon, route, access: "admins", subs: [] });

/** Every screen of the admin panel in menu order. All of them need an ADMIN account. */
export const NAVIGATION: NavCategory[] = [
  {
    key: "overview",
    label: "Overview",
    modules: [mod("dashboard", "Dashboard", LayoutDashboard, "/")],
  },
  {
    key: "clinical",
    label: "Clinical practice",
    modules: [
      mod("doctors", "Doctors", Stethoscope, "/users", "Doctors"),
      mod("patients", "Patients", UsersRound, "/patients", "Patients"),
      mod("assessments", "Assessments", ClipboardList, "/assessments", "Visits"),
      mod("reports", "Reports", FileText, "/reports"),
    ],
  },
  {
    key: "access",
    label: "Access & releases",
    modules: [mod("codes", "Doctor codes", KeyRound, "/doctor-codes"), mod("app-version", "App release", Smartphone, "/app-version")],
  },
  {
    key: "knowledge",
    label: "Medical knowledge",
    modules: [
      mod("content", "Guides", BookOpen, "/content"),
      mod("score-images", "Scoring images", Images, "/score-images"),
      mod("comorbidities", "Comorbidity criteria", Activity, "/comorbidities"),
    ],
  },
  {
    key: "broadcasts",
    label: "Broadcasts",
    modules: [mod("promo", "Promo banners", Megaphone, "/promo"), mod("news", "Breaking news", Newspaper, "/breaking-news")],
  },
];

/** Phone bottom bar stops (the rest live under "More"). */
export const BOTTOM_STOPS = ["dashboard", "doctors", "assessments", "reports"];
