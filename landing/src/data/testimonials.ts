import { ITestimonial } from "@/types";
import { siteDetails } from "./siteDetails";

export const testimonials: ITestimonial[] = [
    {
        name: 'Dr. Sarah Jenkins, MD, FAAD',
        role: 'Senior Consultant Dermatologist',
        message: `${siteDetails.siteName} has transformed our clinic's psoriasis consultations. Having standard photographic reference scales for erythema, thickness, and scaling ensures objective and repeatable grading across our medical team.`,
        avatar: '/images/testimonial-1.png',
    },
    {
        name: 'Dr. Marcus Vance, MD',
        role: 'Associate Professor of Dermatology',
        message: `Tracking patient milestones from Baseline through Week 16 biologics follow-ups is effortless. The automatic PASI 75 and PASI 90 response calculations make documenting therapy efficacy fast and clinically sound.`,
        avatar: '/images/testimonial-2.png',
    },
    {
        name: 'Dr. Elena Rostova',
        role: 'Dermatology Resident & Clinical Researcher',
        message: `Integrating the DLQI score alongside PASI and BSA gives us a truly holistic picture of patient disease burden. It saves valuable minutes in high-volume clinics and generates clean documentation.`,
        avatar: '/images/testimonial-3.png',
    },
];