import { FiActivity, FiLayers, FiTrendingUp, FiFileText, FiCheckCircle, FiUserCheck, FiClock, FiShield, FiPieChart } from "react-icons/fi";
import { IBenefit } from "@/types";

export const benefits: IBenefit[] = [
    {
        title: "Precision PASI & BSA Calculators",
        description: "Eliminate manual calculation errors with intuitive, clinically validated tools designed to follow international dermatology guidelines.",
        bullets: [
            {
                title: "Validated PASI Algorithm",
                description: "Standard body regional weighting (Head 0.1, Arms 0.2, Trunk 0.3, Legs 0.4) with erythema, induration, and desquamation scoring from 0 to 4.",
                icon: <FiActivity size={26} />
            },
            {
                title: "Rule of Nines & Palm Method",
                description: "Quickly assess Body Surface Area (BSA) with interactive region selection or 1% palm method for focal lesions.",
                icon: <FiLayers size={26} />
            },
            {
                title: "Visual Reference Scales",
                description: "Standardized photographic references for erythema, thickness, and scaling to ensure consistent inter-observer grading.",
                icon: <FiCheckCircle size={26} />
            }
        ]
    },
    {
        title: "Longitudinal Patient & Milestone Tracking",
        description: "Effortlessly monitor disease trajectory, document response rates, and compare visits from initial consultation through therapy milestones.",
        bullets: [
            {
                title: "Milestone-Based Follow-Ups",
                description: "Pre-configured visit milestones (Baseline, Week 4, Week 8, Week 12, Week 16, and Long-Term) for clinical continuity.",
                icon: <FiClock size={26} />
            },
            {
                title: "Automatic Response Benchmarks",
                description: "Instant determination of PASI 50, PASI 75, PASI 90, and PASI 100 treatment outcomes for documentation and regulatory criteria.",
                icon: <FiTrendingUp size={26} />
            },
            {
                title: "Integrated Treatment History",
                description: "Log topical regimens, phototherapy, conventional systemic agents, and biologics with response correlations.",
                icon: <FiUserCheck size={26} />
            }
        ]
    },
    {
        title: "Holistic Assessment & Clinical Reports",
        description: "Deliver comprehensive care with patient-reported quality of life metrics and exportable consultation reports.",
        bullets: [
            {
                title: "DLQI & PGA Integration",
                description: "Incorporate the 10-item Dermatology Life Quality Index (0-30) and 5-point Physician Global Assessment seamlessly.",
                icon: <FiPieChart size={26} />
            },
            {
                title: "Instant Clinical Export",
                description: "Generate structured clinical assessment summaries formatted for medical records, referral letters, and reimbursement documentation.",
                icon: <FiFileText size={26} />
            },
            {
                title: "Secure & Encrypted",
                description: "Data transmissions are secured with end-to-end TLS encryption with isolated practitioner-level access.",
                icon: <FiShield size={26} />
            }
        ]
    },
];