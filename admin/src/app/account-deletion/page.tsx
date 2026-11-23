import type { Metadata } from "next";
import { PublicPage } from "../public-page";
import { DeletionForm } from "./deletion-form";

export const metadata: Metadata = {
  title: "Request account & data deletion",
  description: "Request permanent deletion of your PAC Easy doctor account and clinical data.",
  robots: { index: true, follow: true },
};

export default function AccountDeletionPage() {
  return (
    <PublicPage eyebrow="Data privacy · Google Play compliance" title="Request account & data deletion" subtitle="PAC Easy Psoriasis Assessment Calculator · user data erasure">
      <section className="rounded-2xl border border-danger/30 bg-danger-subtle p-6 text-kv leading-relaxed text-body phone:p-5">
        <h2 className="mb-2 text-md font-semibold text-strong">Before you continue</h2>
        <ul className="list-disc space-y-1 pl-5">
          <li>Submitting this form starts the complete erasure of your doctor account.</li>
          <li>All associated patient assessment records, PASI calculation logs and clinical history will be permanently deleted.</li>
          <li>This can&apos;t be undone once processed.</li>
        </ul>
      </section>
      <DeletionForm />
    </PublicPage>
  );
}
