import type { Metadata } from "next";
import Link from "next/link";
import { PublicPage, Section } from "../public-page";

export const metadata: Metadata = {
  title: "Privacy Policy & Medical Disclaimer",
  description: "Privacy Policy and Clinical Decision Support Disclaimer for PAC Easy Psoriasis Assessment Application.",
  robots: { index: true, follow: true },
};

export default function PrivacyPolicyPage() {
  return (
    <PublicPage eyebrow="PAC Easy · Clinical decision support" title="Privacy Policy & Clinical Disclaimer" subtitle="Last updated: September 23, 2026 · Official Google Play compliance document">
      <section className="rounded-2xl border border-warning/30 bg-warning-subtle p-6 text-kv leading-relaxed text-body phone:p-5">
        <h2 className="mb-2 text-md font-semibold text-strong">Medical & clinical decision support disclaimer</h2>
        <p>
          <strong className="text-strong">PAC Easy</strong> is an educational and clinical decision-support calculation aid designed strictly for registered healthcare professionals,
          dermatologists, and medical researchers. It is <strong className="text-strong">NOT</strong> an autonomous medical diagnostic device and does{" "}
          <strong className="text-strong">NOT</strong> provide prescriptive medical instructions. All clinical assessments and treatment decisions remain the sole professional responsibility of the
          attending physician.
        </p>
      </section>

      <Section title="1. Overview & intended audience">
        <p>
          PAC Easy (&quot;we&quot;, &quot;our&quot;, or &quot;us&quot;) provides a longitudinal clinical tracking and calculation tool for psoriasis severity scoring (including PASI, BSA, PGA, NAPSI,
          and DLQI). This application is intended exclusively for authorized healthcare professionals (HCPs) aged 18 and older.
        </p>
      </Section>

      <Section title="2. Information we collect">
        <p>
          <strong>A. Healthcare professional credentials:</strong> When creating an account, we collect practitioner name, phone number, professional email, medical registration/license number
          (e.g., BMDC), degrees, and hospital or chamber affiliation.
        </p>
        <p>
          <strong>B. Patient assessment data:</strong> Clinical metrics entered during patient evaluations, including Body Surface Area (BSA), PASI regional scores, Physician Global Assessment (PGA),
          Nail Psoriasis Severity Index (NAPSI), and Dermatology Life Quality Index (DLQI) responses.
        </p>
        <p>
          <strong>C. Device & diagnostics:</strong> Standard technical parameters (operating system version, IP address, and anonymized crash analytics) used to maintain system security and
          availability.
        </p>
      </Section>

      <Section title="3. Purpose of data processing">
        <p>
          We process data strictly to compute clinical severity scores, render longitudinal milestone comparison charts, generate patient follow-up matrix schedules, and export clinical PDF reports
          on behalf of the registered doctor.
        </p>
        <p>We do not sell, rent, monetize, or trade any personal or patient health data with third-party advertising networks or commercial brokers.</p>
      </Section>

      <Section title="4. Data protection & security">
        <p>
          All data transmitted between the PAC Easy client application and server infrastructure is encrypted using Transport Layer Security (TLS/HTTPS). Assessment records are partitioned under
          strict user-level authorization barriers.
        </p>
      </Section>

      <Section title="5. Account deletion & data erasure (Google Play requirement)">
        <p>
          In full compliance with Google Play Store policies and international data protection laws, registered users have the right to request permanent deletion of their account and all
          associated patient records at any time:
        </p>
        <ul className="list-disc space-y-1.5 pl-5">
          <li>
            <strong>In-app deletion:</strong> Navigate to your Doctor Profile in the app and select &quot;Delete Account &amp; Clinical Data&quot;.
          </li>
          <li>
            <strong>Online web form:</strong> You can submit an immediate deletion request via our{" "}
            <Link href="/account-deletion/" className="text-link hover:underline">
              account deletion portal
            </Link>
            .
          </li>
        </ul>
      </Section>

      <Section title="6. Scientific literature & mathematical basis">
        <p>All scoring methodologies implemented in PAC Easy strictly follow established, peer-reviewed clinical literature:</p>
        <ul className="list-disc space-y-1.5 pl-5">
          <li>
            <strong>PASI:</strong> Fredriksson T, Pettersson U. <em>Severe psoriasis—oral therapy with a new retinoid.</em> Dermatologica. 1978;157(4):238-244.
          </li>
          <li>
            <strong>DLQI:</strong> Finlay AY, Khan GK. <em>Dermatology Life Quality Index (DLQI)—a simple practical measure for routine clinical use.</em> Clin Exp Dermatol. 1994;19(3):210-216.
          </li>
          <li>
            <strong>NAPSI:</strong> Rich P, Scher RK. <em>Nail Psoriasis Severity Index.</em> J Am Acad Dermatol. 2003;49(2):206-212.
          </li>
          <li>
            <strong>BSA:</strong> Wallace Rule of Nines &amp; Palm Method (1% BSA approximation).
          </li>
        </ul>
      </Section>

      <Section title="7. Contact & governance">
        <p>For inquiries regarding this policy, clinical governance, or data erasure requests, please contact:</p>
        <dl className="grid grid-cols-[minmax(8rem,auto)_1fr] gap-x-4 gap-y-1.5">
          <dt className="text-muted-foreground">App</dt>
          <dd>PAC Easy (Psoriasis Assessment Calculator)</dd>
          <dt className="text-muted-foreground">Clinical governance</dt>
          <dd>Dermatology Scientific Support Group</dd>
          <dt className="text-muted-foreground">Support email</dt>
          <dd>privacy@paceasy.org / support@paceasy.org</dd>
          <dt className="text-muted-foreground">Account deletion</dt>
          <dd>
            <Link href="/account-deletion/" className="text-link hover:underline">
              Request deletion online
            </Link>
          </dd>
        </dl>
      </Section>
    </PublicPage>
  );
}
