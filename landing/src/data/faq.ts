import { IFAQ } from "@/types";
import { siteDetails } from "./siteDetails";

export const faqs: IFAQ[] = [
    {
        question: `What scoring algorithms and formulas are used in ${siteDetails.siteName}?`,
        answer: `${siteDetails.siteName} utilizes internationally standardized formulas approved by the European Academy of Dermatology and Venereology (EADV) and the American Academy of Dermatology (AAD). This includes the Psoriasis Area and Severity Index (PASI 0-72), Body Surface Area (BSA) via the Rule of Nines / Palm Method, the 5-point Physician Global Assessment (PGA), and the Dermatology Life Quality Index (DLQI 0-30).`,
    },
    {
        question: `How does longitudinal milestone tracking work?`,
        answer: `You can record patient assessments at predefined clinical intervals (Baseline, Week 4, Week 8, Week 12, Week 16, and ongoing maintenance). The application automatically computes delta changes and benchmarks treatment response rates, including PASI 50, PASI 75, PASI 90, and PASI 100.`,
    },
    {
        question: `Is patient and medical data secure and compliant?`,
        answer: `Yes. All communications are encrypted in transit using industry-standard HTTPS/TLS protocols. Patient records are tied strictly to your authenticated practitioner account and are never shared or sold to third-party advertising brokers.`,
    },
    {
        question: `Does ${siteDetails.siteName} provide an automated medical diagnosis?`,
        answer: `No. ${siteDetails.siteName} is a decision-support, scoring calculator, and clinical documentation tool created for registered healthcare providers. It does not replace clinical evaluation or independent medical judgment.`,
    },
    {
        question: `Can I export patient assessment summaries for medical charts?`,
        answer: `Yes, you can generate clean, structured clinical summary reports for patient charts, specialist referral letters, and health insurance prior authorization documents.`,
    },
    {
        question: `Where can I review the privacy policy for app store compliance?`,
        answer: `You can read our full Privacy Policy anytime by clicking the Privacy Policy link in the navigation menu or visiting /privacy directly on this site.`,
    }
];