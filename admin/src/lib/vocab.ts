import type { Option } from "@/components/shared/form";
import type { StatusTone } from "@/components/ui/status-badge";

const opts = (pairs: [string, string][]): Option[] => pairs.map(([value, label]) => ({ value, label }));
const labels = (o: Option[]) => Object.fromEntries(o.map((x) => [x.value, x.label])) as Record<string, string>;

export const VISIT_LABEL: Record<string, string> = {
  BASELINE: "Baseline",
  WEEK_4: "Week 4",
  WEEK_8: "Week 8",
  WEEK_12: "Week 12",
  WEEK_16: "Week 16",
  OTHER: "Other",
};

/** PASI severity bands used across the app (mild < 10 ≤ moderate ≤ 15 < severe). */
export function pasiTone(score: number | null | undefined): StatusTone {
  if (score === null || score === undefined) return "neutral";
  if (score < 10) return "success";
  if (score <= 15) return "warning";
  return "danger";
}
export function pasiBand(score: number) {
  return score < 10 ? "Mild" : score <= 15 ? "Moderate" : "Severe";
}

export const GENDER_OPTIONS = opts([
  ["MALE", "Male"],
  ["FEMALE", "Female"],
  ["OTHER", "Other"],
]);
export const GENDER_LABEL = labels(GENDER_OPTIONS);

export const PSORIASIS_CATEGORIES = opts([
  ["Plaque Psoriasis", "Plaque Psoriasis"],
  ["Guttate Psoriasis", "Guttate Psoriasis"],
  ["Inverse Psoriasis", "Inverse Psoriasis"],
  ["Pustular Psoriasis", "Pustular Psoriasis"],
  ["Erythrodermic Psoriasis", "Erythrodermic Psoriasis"],
  ["Nail Psoriasis", "Nail Psoriasis"],
]);

export interface TreatmentProtocolOption {
  group: "Topical" | "Systemic" | "Biologic" | "Phototherapy" | "Other/Supportive";
  classModality: string;
  generic: string;
  strength: string;
}

export const TREATMENT_GROUPS = opts([
  ["Topical", "Topical"],
  ["Systemic", "Systemic"],
  ["Biologic", "Biologic"],
  ["Phototherapy", "Phototherapy"],
  ["Other/Supportive", "Other / Supportive"],
]);

export const TREATMENT_PROTOCOL_CATALOG: TreatmentProtocolOption[] = [
  // Topical
  { group: "Topical", classModality: "Corticosteroid", generic: "Clobetasol propionate", strength: "0.05% cream/ointment/scalp application" },
  { group: "Topical", classModality: "Corticosteroid", generic: "Betamethasone valerate", strength: "0.1% cream/ointment" },
  { group: "Topical", classModality: "Corticosteroid", generic: "Betamethasone dipropionate", strength: "Topical preparations; combination with salicylic acid" },
  { group: "Topical", classModality: "Corticosteroid", generic: "Halobetasol propionate", strength: "0.05% topical" },
  { group: "Topical", classModality: "Corticosteroid", generic: "Fluocinolone acetonide", strength: "0.025% topical" },
  { group: "Topical", classModality: "Corticosteroid", generic: "Halcinonide", strength: "0.1% topical" },
  { group: "Topical", classModality: "Vitamin D analogue", generic: "Calcipotriol (calcipotriene)", strength: "Topical; fixed combination with betamethasone dipropionate" },
  { group: "Topical", classModality: "Fixed combination", generic: "Calcipotriol + betamethasone dipropionate", strength: "0.005% + 0.05% ointment/gel/cream" },
  { group: "Topical", classModality: "Keratolytic", generic: "Salicylic acid", strength: "Topical preparations; combination with topical steroids" },
  { group: "Topical", classModality: "Emollient/keratolytic", generic: "Urea", strength: "10% cream and other topical products" },
  { group: "Topical", classModality: "Tar preparation", generic: "Coal tar", strength: "Topical solution/shampoo/compounded preparations" },
  { group: "Topical", classModality: "Retinoid", generic: "Tazarotene", strength: "Topical gel/cream" },
  { group: "Topical", classModality: "Topical immunomodulator", generic: "Tacrolimus", strength: "Topical ointment" },
  { group: "Topical", classModality: "Aryl hydrocarbon receptor agonist", generic: "Tapinarof", strength: "1% cream" },

  // Systemic
  { group: "Systemic", classModality: "Conventional systemic", generic: "Methotrexate", strength: "Oral tablets; injectable forms available" },
  { group: "Systemic", classModality: "Conventional systemic", generic: "Cyclosporine", strength: "Oral capsules/solution" },
  { group: "Systemic", classModality: "Retinoid", generic: "Acitretin", strength: "Oral capsules" },
  { group: "Systemic", classModality: "PDE-4 inhibitor", generic: "Apremilast", strength: "Oral tablets (commonly 30 mg)" },
  { group: "Systemic", classModality: "TYK2 inhibitor", generic: "Deucravacitinib", strength: "Oral tablets (commonly 6 mg)" },
  { group: "Systemic", classModality: "Systemic corticosteroids", generic: "Prednisolone / methylprednisolone", strength: "Oral systemic forms" },

  // Biologic
  { group: "Biologic", classModality: "TNF inhibitor", generic: "Adalimumab", strength: "Injection" },
  { group: "Biologic", classModality: "TNF inhibitor", generic: "Etanercept", strength: "Injection" },
  { group: "Biologic", classModality: "TNF inhibitor", generic: "Infliximab", strength: "IV infusion" },
  { group: "Biologic", classModality: "IL-12/23 inhibitor", generic: "Ustekinumab", strength: "Injection" },
  { group: "Biologic", classModality: "IL-17A inhibitor", generic: "Secukinumab", strength: "Injection" },
  { group: "Biologic", classModality: "IL-17A inhibitor", generic: "Ixekizumab", strength: "Injection" },
  { group: "Biologic", classModality: "IL-23 inhibitor", generic: "Guselkumab", strength: "Injection" },
  { group: "Biologic", classModality: "IL-23 inhibitor", generic: "Risankizumab", strength: "Injection" },

  // Phototherapy
  { group: "Phototherapy", classModality: "UVB", generic: "Narrowband UVB (NB-UVB)", strength: "311–313 nm light treatment" },
  { group: "Phototherapy", classModality: "PUVA", generic: "Psoralen + UVA (PUVA)", strength: "Methoxsalen/psoralen plus UVA equipment" },
  { group: "Phototherapy", classModality: "Excimer", generic: "308 nm excimer laser/light", strength: "Device-based treatment" },

  // Other/Supportive
  { group: "Other/Supportive", classModality: "Emollient", generic: "Light liquid paraffin + white soft paraffin + glycerin", strength: "Cream/lotion/ointment combinations" },
];

export const TREATMENT_SUGGESTIONS = TREATMENT_PROTOCOL_CATALOG.map(
  (t) => `${t.generic} (${t.strength})`,
);

export const TREATMENT_PROTOCOL_OPTIONS: Option[] = TREATMENT_PROTOCOL_CATALOG.map((t) => ({
  value: `${t.generic} (${t.strength})`,
  label: `${t.generic} — ${t.strength}`,
  description: `${t.group} • ${t.classModality}`,
  keywords: `${t.group} ${t.classModality} ${t.generic}`,
}));

export const CONTENT_CATEGORIES = opts([
  ["CALCULATOR_TUTORIAL", "Calculator tutorial"],
  ["COMORBIDITY_GUIDE", "Comorbidity guide"],
  ["GENERAL", "General information"],
  ["HELP", "Help & support"],
]);
export const CONTENT_CATEGORY_LABEL = labels(CONTENT_CATEGORIES);

export const SCORE_IMAGE_CATEGORIES = opts([
  ["ERYTHEMA", "Erythema (PASI)"],
  ["SCALING", "Scaling (PASI)"],
  ["THICKNESS", "Thickness (PASI)"],
  ["NAIL", "Nail (NAPSI)"],
  ["SELECTED_NAIL", "Selected nail"],
  ["FINGER", "Finger anatomy"],
  ["OTHER", "Other / guides"],
]);
export const SCORE_IMAGE_CATEGORY_LABEL = labels(SCORE_IMAGE_CATEGORIES);

export const COMORBIDITY_CATEGORIES = opts([
  ["ARTHRITIS", "Psoriatic arthritis"],
  ["OBESITY", "Obesity & BMI"],
  ["BLOOD_PRESSURE", "Blood pressure"],
  ["DYSLIPIDEMIA", "Dyslipidemia / CVD"],
  ["GLYCEMIA", "Glycemia / diabetes"],
  ["METABOLIC_SYNDROME", "Metabolic syndrome"],
  ["ALCOHOL_TOBACCO", "Alcohol & tobacco"],
  ["ANXIETY_DEPRESSION", "Anxiety / depression"],
  ["NEOPLASIA", "Neoplasia (cancer)"],
  ["FATTY_LIVER", "Fatty liver (NAFLD)"],
  ["IBD", "Inflammatory bowel (IBD)"],
  ["KIDNEY", "Kidney disease (CKD)"],
]);
export const COMORBIDITY_CATEGORY_LABEL = labels(COMORBIDITY_CATEGORIES);

export const CRITERION_TYPES = opts([
  ["TOGGLE", "Toggle (yes / no)"],
  ["SELECT", "Select from options"],
  ["NUMBER", "Number input"],
]);
export const CRITERION_TYPE_LABEL = labels(CRITERION_TYPES);

export const RISK_LEVELS = opts([
  ["LOW", "Low"],
  ["MODERATE", "Moderate"],
  ["HIGH", "High"],
  ["CRITICAL", "Critical"],
]);
export const RISK_TONE: Record<string, StatusTone> = { LOW: "success", MODERATE: "warning", HIGH: "danger", CRITICAL: "danger" };

export const PROMO_POSITIONS = opts([
  ["HERO", "Hero banner"],
  ["SIDEBAR", "Sidebar widget"],
  ["POPUP", "Popup"],
  ["BANNER", "Top banner"],
  ["FOOTER", "Footer"],
]);
export const PROMO_POSITION_LABEL = labels(PROMO_POSITIONS);

export const NEWS_BADGES = opts([
  ["BREAKING", "Breaking"],
  ["UPDATE", "Update"],
  ["ALERT", "Alert"],
  ["NOTICE", "Notice"],
]);
export const NEWS_BADGE_LABEL = labels(NEWS_BADGES);
export const NEWS_BADGE_TONE: Record<string, StatusTone> = { BREAKING: "danger", UPDATE: "info", ALERT: "warning", NOTICE: "neutral" };
