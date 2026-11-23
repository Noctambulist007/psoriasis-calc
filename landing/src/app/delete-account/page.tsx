import React from "react";
import type { Metadata } from "next";
import Link from "next/link";
import Container from "@/components/Container";
import DeleteAccountForm from "./DeleteAccountForm";
import {
  FiArrowLeft,
  FiShield,
  FiFileText,
  FiClock,
  FiSmartphone,
  FiCheckCircle,
  FiHelpCircle,
} from "react-icons/fi";

export const metadata: Metadata = {
  title: "Request Account & Data Deletion | PAC Easy",
  description:
    "Submit an official request to permanently delete your PAC Easy doctor account, login credentials, patient tracking logs, and clinical assessments.",
};

export default function DeleteAccountPage() {
  return (
    <div className="pt-28 pb-20 bg-slate-50/60 min-h-screen">
      <Container className="max-w-4xl">
        {/* Navigation Breadcrumb */}
        <div className="mb-6">
          <Link
            href="/"
            className="inline-flex items-center gap-2 text-sm font-medium text-slate-600 hover:text-primary transition-colors"
          >
            <FiArrowLeft /> Back to Home
          </Link>
        </div>

        {/* Header Title Card */}
        <div className="bg-white rounded-2xl shadow-sm border border-slate-200/80 p-6 md:p-10 mb-8">
          <div className="flex items-center gap-3 mb-2.5">
            <span className="p-2 bg-rose-50 text-rose-600 rounded-xl">
              <FiShield className="text-xl" />
            </span>
            <span className="text-xs font-bold tracking-wider text-rose-600 uppercase">
              Google Play User Data Compliance
            </span>
          </div>

          <h1 className="text-3xl md:text-4xl font-extrabold tracking-tight text-slate-900 mb-3">
            Account &amp; Data Deletion Request
          </h1>
          <p className="text-base text-slate-600 leading-relaxed max-w-3xl">
            In full compliance with Google Play Store data safety policies and healthcare privacy
            standards, PAC Easy enables healthcare professionals to request the permanent deletion of
            their account, authentication credentials, and all associated patient clinical records.
          </p>
        </div>

        {/* Policy Highlights Cards */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-5 mb-8">
          <div className="bg-white rounded-2xl border border-slate-200/80 p-5 shadow-2xs space-y-2">
            <div className="w-10 h-10 rounded-xl bg-sky-50 text-primary flex items-center justify-center font-bold">
              <FiFileText className="text-lg" />
            </div>
            <h2 className="text-base font-bold text-slate-900">What Gets Deleted</h2>
            <p className="text-xs text-slate-600 leading-relaxed">
              Your practitioner profile, phone number, email, credentials, patient profiles, PASI/BSA
              scores, and generated PDF reports are permanently purged.
            </p>
          </div>

          <div className="bg-white rounded-2xl border border-slate-200/80 p-5 shadow-2xs space-y-2">
            <div className="w-10 h-10 rounded-xl bg-amber-50 text-amber-600 flex items-center justify-center font-bold">
              <FiClock className="text-lg" />
            </div>
            <h2 className="text-base font-bold text-slate-900">Retention &amp; Timeline</h2>
            <p className="text-xs text-slate-600 leading-relaxed">
              Requests are processed within 14 to 30 business days. Once verified, active data and database
              backups are permanently erased.
            </p>
          </div>

          <div className="bg-white rounded-2xl border border-slate-200/80 p-5 shadow-2xs space-y-2">
            <div className="w-10 h-10 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center font-bold">
              <FiSmartphone className="text-lg" />
            </div>
            <h2 className="text-base font-bold text-slate-900">In-App Deletion</h2>
            <p className="text-xs text-slate-600 leading-relaxed">
              You can also request deletion directly inside the mobile app: Navigate to{" "}
              <strong>Doctor Tab &gt; Profile Settings &gt; Delete Account</strong>.
            </p>
          </div>
        </div>

        {/* Main Request Form */}
        <div className="mb-10">
          <DeleteAccountForm />
        </div>

        {/* Google Play Policy Disclosures Accordion / Info Box */}
        <div className="bg-white rounded-2xl shadow-sm border border-slate-200/80 p-6 md:p-8 space-y-6 text-slate-700 text-sm">
          <h2 className="text-xl font-bold text-slate-900 flex items-center gap-2">
            <FiHelpCircle className="text-primary" /> Data Deletion &amp; Retention Policy Details
          </h2>

          <div className="space-y-4 text-xs md:text-sm leading-relaxed text-slate-600">
            <div>
              <h3 className="font-semibold text-slate-900 mb-1 flex items-center gap-1.5">
                <FiCheckCircle className="text-emerald-600" /> 1. Types of Data Permanently Deleted
              </h3>
              <p>When an account deletion request is executed, the following categories of data are purged:</p>
              <ul className="list-disc pl-6 mt-1.5 space-y-1 text-slate-600">
                <li><strong>Practitioner Identity:</strong> Full Name, Registered Phone Number, Registered Email Address, Medical License / Registration Number, and encrypted password credentials.</li>
                <li><strong>Patient Rosters:</strong> All patient profiles and clinical identification records created under your account.</li>
                <li><strong>Clinical Assessment Logs:</strong> All historical Psoriasis Area and Severity Index (PASI), Body Surface Area (BSA), Physician Global Assessment (PGA), and Dermatology Life Quality Index (DLQI) scores.</li>
                <li><strong>Visit History &amp; Regimens:</strong> Milestone evaluations (Baseline, Week 4, Week 8, Week 12, etc.) and treatment notes.</li>
                <li><strong>Generated Summaries:</strong> Any cached clinical PDF reports.</li>
              </ul>
            </div>

            <hr className="border-slate-100" />

            <div>
              <h3 className="font-semibold text-slate-900 mb-1 flex items-center gap-1.5">
                <FiCheckCircle className="text-emerald-600" /> 2. Data Retention Period
              </h3>
              <p>
                In compliance with international healthcare software guidelines and Google Play Store
                policies, deletion requests are verified and executed within <strong>14 to 30 calendar days</strong>.
                No personal, patient, or telemetry data is retained or sold for advertising purposes.
              </p>
            </div>

            <hr className="border-slate-100" />

            <div>
              <h3 className="font-semibold text-slate-900 mb-1 flex items-center gap-1.5">
                <FiCheckCircle className="text-emerald-600" /> 3. Need Immediate Assistance?
              </h3>
              <p>
                If you encounter any difficulty submitting this form or have urgent data compliance inquiries,
                you can contact our data protection desk directly at{" "}
                <a
                  href="mailto:support@paceasy.app?subject=Urgent%20Account%20Deletion%20Assistance"
                  className="text-primary font-semibold underline"
                >
                  support@paceasy.app
                </a>
                .
              </p>
            </div>
          </div>
        </div>
      </Container>
    </div>
  );
}
