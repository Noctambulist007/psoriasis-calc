import { IMenuItem, ISocials } from "@/types";

export const footerDetails: {
    subheading: string;
    quickLinks: IMenuItem[];
    email: string;
    telephone: string;
    socials: ISocials;
} = {
    subheading: "Validated clinical calculation, longitudinal milestone tracking, and decision support for dermatology professionals.",
    quickLinks: [
        {
            text: "Clinical Calculators",
            url: "#benefits"
        },
        {
            text: "Clinical Standards",
            url: "#standards"
        },
        {
            text: "Clinician Feedback",
            url: "#testimonials"
        },
        {
            text: "FAQ",
            url: "#faq"
        },
        {
            text: "Privacy Policy",
            url: "/privacy"
        },
        {
            text: "Delete Account / Data",
            url: "/delete-account"
        }
    ],
    email: 'support@paceasy.app',
    telephone: '+1 (800) 555-PACE',
    socials: {
        twitter: 'https://twitter.com',
        facebook: 'https://facebook.com',
        linkedin: 'https://www.linkedin.com',
        instagram: 'https://www.instagram.com',
    }
}