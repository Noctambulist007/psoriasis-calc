import React from "react";
import type { Metadata } from "next";
import Link from "next/link";
import Container from "@/components/Container";
import { FiArrowLeft, FiShield, FiLock, FiCheckCircle, FiMail } from "react-icons/fi";

export const metadata: Metadata = {
  title: "Privacy Policy | PAC Easy",
  description: "Privacy policy, clinical data safety, and compliance information for the PAC Easy mobile application.",
};

export default function PrivacyPage() {
  return (
    <div className="pt-28 pb-20 bg-slate-50/50 min-h-screen">
      <Container className="max-w-4xl">
        <div className="mb-6">
          <Link
            href="/"
            className="inline-flex items-center gap-2 text-sm font-medium text-slate-600 hover:text-primary transition-colors"
          >
            <FiArrowLeft /> Back to Home
          </Link>
        </div>

        <div className="bg-white rounded-2xl shadow-sm border border-slate-200/80 p-6 md:p-12 text-slate-800">
          <div className="flex items-center gap-3 mb-2">
            <span className="p-2 bg-sky-50 text-primary rounded-lg">
              <FiShield className="text-xl" />
            </span>
            <span className="text-xs font-semibold tracking-wider text-primary uppercase">
              Compliance & Safety
            </span>
          </div>

          <h1 className="text-3xl md:text-4xl font-extrabold tracking-tight text-slate-900 mb-2">
            Privacy Policy for PAC Easy
          </h1>
          <p className="text-sm text-slate-500 mb-8">
            Last Updated: September 17, 2026
          </p>

          <div className="prose prose-slate max-w-none space-y-8 text-base leading-relaxed text-slate-700">
            <section>
              <p>
                <strong>PAC Easy</strong> (&quot;we&quot;, &quot;our&quot;, or &quot;us&quot;) provides a clinical calculator,
                severity assessment, and patient tracking tool engineered for licensed healthcare professionals and dermatologists.
                This Privacy Policy outlines our standards and practices regarding the collection, use, disclosure, and protection
                of personal and clinical information when using the PAC Easy mobile and web applications.
              </p>
            </section>

            <hr className="border-slate-200" />

            <section>
              <h2 className="text-xl font-bold text-slate-900 mb-3 flex items-center gap-2">
                <FiCheckCircle className="text-primary" /> 1. Information We Collect
              </h2>
              
              <h3 className="text-base font-semibold text-slate-900 mt-4 mb-2">
                A. Healthcare Professional Account Data
              </h3>
              <p>
                When you create an account to use PAC Easy, we collect:
              </p>
              <ul className="list-disc pl-6 space-y-1">
                <li>Full name, email address, and mobile phone number.</li>
                <li>Professional details: Medical registration / license number, clinical qualifications, specialization, and hospital or clinic affiliation.</li>
                <li>Securely hashed authentication credentials.</li>
              </ul>

              <h3 className="text-base font-semibold text-slate-900 mt-4 mb-2">
                B. Patient &amp; Clinical Assessment Data
              </h3>
              <p>
                To provide clinical calculation and longitudinal milestone tracking, you may input patient-related parameters:
              </p>
              <ul className="list-disc pl-6 space-y-1">
                <li>Patient identifiers: Name, gender, and age / date of birth.</li>
                <li>Clinical severity scores: Body Surface Area (BSA), Psoriasis Area and Severity Index (PASI), Physician Global Assessment (PGA), and Dermatology Life Quality Index (DLQI).</li>
                <li>Milestone visit records: Baseline, Week 4, Week 8, Week 12, Week 16+, treatment regimens, and clinical follow-up notes.</li>
              </ul>

              <h3 className="text-base font-semibold text-slate-900 mt-4 mb-2">
                C. Clinical Photos (Optional)
              </h3>
              <p>
                Lesion or clinical documentation photos uploaded solely for practitioner reference and milestone comparison.
              </p>

              <h3 className="text-base font-semibold text-slate-900 mt-4 mb-2">
                D. Technical &amp; Diagnostic Logs
              </h3>
              <p>
                Standard operational metrics including device model, operating system version, and anonymous network logs to diagnose errors and optimize app performance.
              </p>
            </section>

            <hr className="border-slate-200" />

            <section>
              <h2 className="text-xl font-bold text-slate-900 mb-3 flex items-center gap-2">
                <FiCheckCircle className="text-primary" /> 2. How We Use Information
              </h2>
              <p>Collected data is used strictly to:</p>
              <ul className="list-disc pl-6 space-y-1">
                <li>Compute accurate clinical severity scores (BSA, PASI, PGA, DLQI).</li>
                <li>Track longitudinal patient milestone progression and treatment response rates (PASI 50, PASI 75, PASI 90, PASI 100).</li>
                <li>Authenticate physician accounts and protect data access.</li>
                <li>Generate exportable clinical summaries for medical charts and patient consultations.</li>
              </ul>
              <div className="p-4 bg-sky-50/80 border border-sky-200 rounded-xl text-sky-900 font-medium mt-4">
                We do NOT sell, rent, trade, or monetize personal or patient information to third parties, data brokers, or advertising networks.
              </div>
            </section>

            <hr className="border-slate-200" />

            <section>
              <h2 className="text-xl font-bold text-slate-900 mb-3 flex items-center gap-2">
                <FiLock className="text-primary" /> 3. Medical &amp; Clinical Disclaimer
              </h2>
              <p>
                <strong>PAC Easy</strong> is designed as a calculation, assessment, and clinical documentation aid for licensed
                healthcare practitioners. The application does not provide autonomous clinical diagnoses, prescriptive mandates,
                or emergency medical triage. Medical diagnosis and patient care decisions remain solely the professional
                responsibility of the attending physician.
              </p>
            </section>

            <hr className="border-slate-200" />

            <section>
              <h2 className="text-xl font-bold text-slate-900 mb-3 flex items-center gap-2">
                <FiShield className="text-primary" /> 4. Data Security &amp; Storage
              </h2>
              <ul className="list-disc pl-6 space-y-1">
                <li><strong>Encryption in Transit:</strong> All data transmitted between the mobile app and backend services is encrypted using industry-standard HTTPS/TLS protocols.</li>
                <li><strong>Practitioner-Isolated Storage:</strong> Patient records are isolated to your authenticated account and cannot be inspected by other users.</li>
                <li><strong>Access Governance:</strong> Restricted database permissions with strict authentication controls.</li>
              </ul>
            </section>

            <hr className="border-slate-200" />

            <section>
              <h2 className="text-xl font-bold text-slate-900 mb-3 flex items-center gap-2">
                <FiCheckCircle className="text-primary" /> 5. Account &amp; Patient Data Deletion (Google Play Compliance)
              </h2>
              <p>
                Under Google Play Store policies and international data privacy regulations, you maintain full control over your data:
              </p>
              <ul className="list-disc pl-6 space-y-1">
                <li>You may request complete and permanent deletion of your account and all associated patient records at any time.</li>
                <li>
                  To initiate deletion, use our dedicated{" "}
                  <Link href="/delete-account" className="text-primary font-semibold underline">
                    Account &amp; Data Deletion Request Portal
                  </Link>
                  , use the in-app deletion control within Doctor Profile settings, or email our support desk at{" "}
                  <a href="mailto:support@paceasy.app" className="text-primary font-medium underline">
                    support@paceasy.app
                  </a>{" "}
                  with the subject line &quot;Data Deletion Request&quot;.
                </li>
                <li>Upon request verification, all associated personal and clinical data will be permanently purged from our active databases within 14–30 business days.</li>
              </ul>
            </section>

            <hr className="border-slate-200" />

            <section>
              <h2 className="text-xl font-bold text-slate-900 mb-3 flex items-center gap-2">
                <FiMail className="text-primary" /> 6. Contact Us
              </h2>
              <p>
                If you have questions, feedback, or compliance inquiries regarding this Privacy Policy:
              </p>
              <div className="bg-slate-50 p-4 rounded-xl border border-slate-200 mt-2 space-y-1 text-sm">
                <p><strong>App:</strong> PAC Easy</p>
                <p><strong>Email:</strong> support@paceasy.app</p>
                <p><strong>Organization:</strong> PAC Easy Clinical Team</p>
              </div>
            </section>
          </div>
        </div>
      </Container>
    </div>
  );
}
