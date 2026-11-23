import { IPricing } from "@/types";

export const tiers: IPricing[] = [
    {
        name: 'Practitioner',
        price: 'Free',
        features: [
            'PASI, BSA, PGA & DLQI Calculators',
            'Visual photographic reference guide',
            'Instant score calculations',
            'Standard treatment guidelines reference',
            'Unlimited on-device calculations',
        ],
    },
    {
        name: 'Clinical Specialist',
        price: 'Pro',
        features: [
            'All Practitioner features',
            'Full patient profile & cohort management',
            'Milestone visit tracking (W4, W8, W12, W16+)',
            'Automated PASI 50/75/90/100 response analysis',
            'Exportable clinical summary reports',
            'Secure cross-device synchronization',
        ],
    },
    {
        name: 'Hospital & Department',
        price: 'Custom',
        features: [
            'All Clinical Specialist features',
            'Multi-practitioner department accounts',
            'Clinical registry data integration',
            'Custom EHR / EMR export formats',
            'Priority clinical support & onboarding',
            'Dedicated compliance & audit logging',
        ],
    },
];