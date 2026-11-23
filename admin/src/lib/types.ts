/** Shapes returned by the PAC Easy NestJS API (backend/src). Only the fields the admin reads. */

export type Role = "DOCTOR" | "ADMIN";
export type Gender = "MALE" | "FEMALE" | "OTHER";

export interface Counts {
  patients: number;
  assessments: number;
  reports: number;
}

export interface User {
  id: string;
  name: string;
  email: string | null;
  phone: string | null;
  role: Role;
  specialization: string | null;
  hospital: string | null;
  degrees: string | null;
  regNumber: string | null;
  avatarUrl: string | null;
  verificationCode: string | null;
  isActive: boolean;
  createdAt: string;
  _count?: Counts;
}

export interface ReportRef {
  id: string;
  pdfUrl: string | null;
  createdAt?: string;
}

export interface Assessment {
  id: string;
  patientId: string;
  userId: string;
  visitType: string;
  visitDate: string;
  bsaTotal: number;
  pasiScore: number;
  pasi50?: boolean;
  pasi75?: boolean;
  pasi90?: boolean;
  pgaScore: string | null;
  dlqiScore: number | null;
  napsiTotal: number;
  dermoscopicVascular?: string | null;
  dermoscopicScale?: string | null;
  dermoscopicBackground?: string | null;
  dermoscopicAdditional?: string | null;
  adverseEffects?: string | null;
  comorbiditiesRisks?: { flaggedSummary?: string[] } | null;
  notes?: string | null;
  createdAt: string;
  patient?: { id: string; name: string; mobileNumber?: string | null; gender?: Gender | null };
  user?: { id: string; name: string; email: string | null };
  report?: ReportRef | null;
}

export interface Patient {
  id: string;
  userId: string;
  name: string;
  mobileNumber: string | null;
  gender: Gender | null;
  dateOfBirth: string | null;
  notes: string | null;
  category: string | null;
  subcategory: string | null;
  firstTreatment: string | null;
  secondTreatment: string | null;
  createdAt: string;
}

export interface PatientWithDetails extends Patient {
  user?: {
    id: string;
    email: string | null;
    phone: string | null;
    name: string;
    specialization?: string | null;
    hospital?: string | null;
  } | null;
  assessments: Assessment[];
  _count?: {
    assessments: number;
  };
}

export interface DoctorPatient extends Patient {
  assessmentsCount: number;
  reportsCount: number;
  latestAssessment: (Pick<Assessment, "id" | "visitType" | "visitDate" | "pasiScore" | "bsaTotal" | "pgaScore" | "dlqiScore" | "napsiTotal"> & { reportId: string | null }) | null;
  assessments: Assessment[];
}

export interface DoctorDetails {
  doctor: User;
  stats: {
    totalPatients: number;
    totalAssessments: number;
    totalReports: number;
    avgPasi: number;
    avgBsa: number;
    avgNapsi: number;
    severityBreakdown: { mild: number; moderate: number; severe: number };
    categoryBreakdown: Record<string, number>;
  };
  patients: DoctorPatient[];
}

export interface Report {
  id: string;
  assessmentId: string;
  patientId: string;
  userId: string;
  createdAt: string;
  patient?: { id: string; name: string };
  user?: { id: string; name: string; email: string | null };
  assessment?: Assessment;
}

export interface AppVersionConfig {
  id: string;
  platform: string;
  latestVersion: string;
  latestBuildNumber: number;
  minRequiredVersion: string;
  minRequiredBuildNumber: number;
  forceUpdate: boolean;
  updateUrl: string;
  title: string;
  message: string;
  releaseNotes: string | null;
  updatedAt: string;
}

export interface Dashboard {
  usersCount: number;
  doctorsCount: number;
  patientsCount: number;
  assessmentsCount: number;
  reportsCount: number;
  guestSessionsCount: number;
  guestCalculationsCount: number;
  totalDoctorCodes: number;
  usedDoctorCodes: number;
  totalDoctorsWithCode: number;
  appVersionConfig: AppVersionConfig | null;
  averages: { pasiScore: number; bsaTotal: number; napsiTotal: number };
  recentAssessments: Assessment[];
  usersList: User[];
  recentGuestSessions: GuestSession[];
  comorbidityDistribution: { name: string; count: number }[];
}

export interface GuestSession {
  id: string;
  ipAddress: string;
  deviceInfo: { deviceType?: string; platform?: string; browser?: string; model?: string } | null;
  geoLocation: { city?: string; country?: string } | null;
  assessmentsMade: number;
  createdAt: string;
  lastActive: string;
}

export interface DoctorCode {
  id: string;
  code: string;
  notes: string | null;
  usedAt: string | null;
  createdAt: string;
  usageCount: number;
  registeredDoctors: Pick<User, "id" | "name" | "email" | "phone" | "hospital" | "specialization" | "createdAt">[];
}

export interface Content {
  id: string;
  slug: string;
  title: string;
  category: string;
  htmlContent: string;
  isPublished: boolean;
  order: number;
  updatedAt: string;
}

export interface ScoreImage {
  id: string;
  title: string;
  category: string;
  score: number;
  imageUrl: string;
  description: string | null;
}

export interface Comorbidity {
  id: string;
  code: string;
  category: string;
  title: string;
  description: string | null;
  helpText: string | null;
  options: string[] | null;
  type: string;
  riskLevel: string | null;
  order: number;
}

export interface Promo {
  id: string;
  title: string;
  subtitle: string | null;
  imageUrl: string;
  linkUrl: string | null;
  position: string;
  isActive: boolean;
  order: number;
}

export interface BreakingNews {
  id: string;
  title: string;
  content: string | null;
  linkUrl: string | null;
  badge: string | null;
  priority: number;
  isActive: boolean;
  createdAt: string;
}
