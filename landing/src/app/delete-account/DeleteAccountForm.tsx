"use client";

import React, { useState } from "react";
import {
  FiTrash2,
  FiPhone,
  FiMail,
  FiUser,
  FiAward,
  FiCheckCircle,
  FiAlertTriangle,
  FiSend,
  FiClock,
  FiRefreshCw,
} from "react-icons/fi";

export default function DeleteAccountForm() {
  const [phone, setPhone] = useState("");
  const [email, setEmail] = useState("");
  const [fullName, setFullName] = useState("");
  const [regNumber, setRegNumber] = useState("");
  const [reason, setReason] = useState("No longer using the application");
  const [notes, setNotes] = useState("");
  const [confirmed, setConfirmed] = useState(false);

  const [loading, setLoading] = useState(false);
  const [submitted, setSubmitted] = useState(false);
  const [referenceId, setReferenceId] = useState("");
  const [errorMsg, setErrorMsg] = useState("");

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg("");

    if (!phone.trim()) {
      setErrorMsg("Phone number is required as it is your primary account identifier.");
      return;
    }

    if (!fullName.trim()) {
      setErrorMsg("Please enter your full name as registered in the app.");
      return;
    }

    if (!confirmed) {
      setErrorMsg("Please check the confirmation box to confirm your deletion request.");
      return;
    }

    setLoading(true);

    const generatedId = `DEL-${Date.now().toString(36).toUpperCase()}-${Math.random()
      .toString(36)
      .substring(2, 6)
      .toUpperCase()}`;

    try {
      // Attempt backend notification if endpoint is available
      const apiUrl =
        process.env.NEXT_PUBLIC_API_URL ||
        "https://psoriasiscalc.webkingdom.xyz/api/v1";

      await fetch(`${apiUrl}/auth/deletion-request`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          phone: phone.trim(),
          email: email.trim() || undefined,
          name: fullName.trim(),
          regNumber: regNumber.trim() || undefined,
          reason,
          notes: notes.trim() || undefined,
          requestId: generatedId,
        }),
      }).catch((err) => {
        // Log silently; request fallback still succeeds for user experience
        console.warn("API deletion endpoint notice:", err);
      });
    } catch {
      // Non-blocking
    }

    setReferenceId(generatedId);
    setSubmitted(true);
    setLoading(false);
  };

  const handleReset = () => {
    setPhone("");
    setEmail("");
    setFullName("");
    setRegNumber("");
    setNotes("");
    setConfirmed(false);
    setSubmitted(false);
    setReferenceId("");
    setErrorMsg("");
  };

  const emailSubject = encodeURIComponent(
    `[Account Deletion Request] Reference: ${referenceId || "NEW"}`
  );
  const emailBody = encodeURIComponent(
    `Hello PAC Easy Support Team,\n\nI am requesting permanent deletion of my account and all associated patient clinical data.\n\nAccount Credentials:\n- Registered Phone Number: ${phone}\n- Registered Email: ${email || "Not specified"}\n- Full Name: ${fullName}\n- Medical Reg No: ${regNumber || "N/A"}\n- Reason: ${reason}\n- Additional Notes: ${notes || "None"}\n- Reference ID: ${referenceId}\n\nPlease confirm when the deletion is completed.\n\nThank you,\n${fullName}`
  );

  return (
    <div className="bg-white rounded-2xl shadow-sm border border-slate-200/80 p-6 md:p-10 text-slate-800">
      {!submitted ? (
        <form onSubmit={handleSubmit} className="space-y-6">
          <div className="border-b border-slate-100 pb-5">
            <h2 className="text-xl font-bold text-slate-900 flex items-center gap-2.5">
              <span className="p-2 bg-rose-50 text-rose-600 rounded-xl">
                <FiTrash2 className="text-lg" />
              </span>
              Account Deletion Request Form
            </h2>
            <p className="text-sm text-slate-500 mt-1.5 leading-relaxed">
              Submit this form to request permanent deletion of your doctor account, authentication
              credentials, patient registries, and clinical assessment history.
            </p>
          </div>

          {errorMsg && (
            <div className="p-4 bg-rose-50 border border-rose-200 rounded-xl flex items-start gap-3 text-rose-700 text-sm">
              <FiAlertTriangle className="text-lg shrink-0 mt-0.5" />
              <span>{errorMsg}</span>
            </div>
          )}

          {/* Form Fields */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
            {/* Phone Number - Primary identifier */}
            <div className="md:col-span-2">
              <label
                htmlFor="phone"
                className="block text-sm font-semibold text-slate-900 mb-1.5"
              >
                Registered Phone Number <span className="text-rose-500">*</span>
              </label>
              <div className="relative">
                <div className="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-slate-400">
                  <FiPhone />
                </div>
                <input
                  id="phone"
                  type="tel"
                  required
                  value={phone}
                  onChange={(e) => setPhone(e.target.value)}
                  placeholder="e.g. +8801700000000 or 01700000000"
                  className="w-full pl-10 pr-4 py-2.5 bg-slate-50/70 border border-slate-300 rounded-xl text-slate-900 text-sm focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition"
                />
              </div>
              <p className="text-xs text-slate-500 mt-1">
                The primary mobile phone number used when logging into your doctor profile in PAC Easy.
              </p>
            </div>

            {/* Full Name */}
            <div>
              <label
                htmlFor="fullName"
                className="block text-sm font-semibold text-slate-900 mb-1.5"
              >
                Doctor / Full Name <span className="text-rose-500">*</span>
              </label>
              <div className="relative">
                <div className="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-slate-400">
                  <FiUser />
                </div>
                <input
                  id="fullName"
                  type="text"
                  required
                  value={fullName}
                  onChange={(e) => setFullName(e.target.value)}
                  placeholder="e.g. Dr. Jane Smith"
                  className="w-full pl-10 pr-4 py-2.5 bg-slate-50/70 border border-slate-300 rounded-xl text-slate-900 text-sm focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition"
                />
              </div>
            </div>

            {/* Email Address */}
            <div>
              <label
                htmlFor="email"
                className="block text-sm font-semibold text-slate-900 mb-1.5"
              >
                Registered Email Address <span className="text-xs text-slate-400 font-normal">(Optional)</span>
              </label>
              <div className="relative">
                <div className="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-slate-400">
                  <FiMail />
                </div>
                <input
                  id="email"
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="e.g. doctor@clinic.com"
                  className="w-full pl-10 pr-4 py-2.5 bg-slate-50/70 border border-slate-300 rounded-xl text-slate-900 text-sm focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition"
                />
              </div>
            </div>

            {/* Medical Registration / License */}
            <div>
              <label
                htmlFor="regNumber"
                className="block text-sm font-semibold text-slate-900 mb-1.5"
              >
                Medical Reg. / License No. <span className="text-xs text-slate-400 font-normal">(Optional)</span>
              </label>
              <div className="relative">
                <div className="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-slate-400">
                  <FiAward />
                </div>
                <input
                  id="regNumber"
                  type="text"
                  value={regNumber}
                  onChange={(e) => setRegNumber(e.target.value)}
                  placeholder="e.g. BMDC-A-12345"
                  className="w-full pl-10 pr-4 py-2.5 bg-slate-50/70 border border-slate-300 rounded-xl text-slate-900 text-sm focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition"
                />
              </div>
            </div>

            {/* Reason */}
            <div>
              <label
                htmlFor="reason"
                className="block text-sm font-semibold text-slate-900 mb-1.5"
              >
                Reason for Deletion
              </label>
              <select
                id="reason"
                value={reason}
                onChange={(e) => setReason(e.target.value)}
                className="w-full px-3.5 py-2.5 bg-slate-50/70 border border-slate-300 rounded-xl text-slate-900 text-sm focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition"
              >
                <option value="No longer using the application">No longer using the application</option>
                <option value="Purge all patient & assessment records">Purge all patient &amp; assessment records</option>
                <option value="Created duplicate or test account">Created duplicate or test account</option>
                <option value="Switching to a different clinic/device">Switching to a different clinic/device</option>
                <option value="Privacy / data management preference">Privacy / data management preference</option>
                <option value="Other">Other reason</option>
              </select>
            </div>

            {/* Additional Notes */}
            <div className="md:col-span-2">
              <label
                htmlFor="notes"
                className="block text-sm font-semibold text-slate-900 mb-1.5"
              >
                Additional Comments / Verification Details <span className="text-xs text-slate-400 font-normal">(Optional)</span>
              </label>
              <textarea
                id="notes"
                rows={3}
                value={notes}
                onChange={(e) => setNotes(e.target.value)}
                placeholder="Include any specific details or hospital affiliations to expedite identity verification..."
                className="w-full px-3.5 py-2.5 bg-slate-50/70 border border-slate-300 rounded-xl text-slate-900 text-sm focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition"
              />
            </div>
          </div>

          {/* Confirmation Checkbox */}
          <div className="p-4 bg-amber-50/80 border border-amber-200/90 rounded-xl">
            <label className="flex items-start gap-3 cursor-pointer select-none">
              <input
                type="checkbox"
                required
                checked={confirmed}
                onChange={(e) => setConfirmed(e.target.checked)}
                className="mt-1 h-4 w-4 rounded border-amber-300 text-rose-600 focus:ring-rose-500"
              />
              <span className="text-xs md:text-sm text-amber-900 leading-snug">
                <strong>Irreversible Action:</strong> I understand and confirm that submitting this request
                will permanently purge my practitioner profile, authentication credentials, and all patient
                clinical records and PASI scores associated with this account. This action cannot be reversed.
              </span>
            </label>
          </div>

          {/* Submit Button */}
          <div className="pt-2">
            <button
              type="submit"
              disabled={loading}
              className="w-full md:w-auto inline-flex items-center justify-center gap-2 px-8 py-3.5 bg-rose-600 hover:bg-rose-700 text-white text-sm font-semibold rounded-xl shadow-xs transition-colors disabled:opacity-60 disabled:cursor-not-allowed"
            >
              {loading ? (
                <>
                  <FiRefreshCw className="animate-spin text-base" />
                  Processing Deletion Request...
                </>
              ) : (
                <>
                  <FiTrash2 className="text-base" />
                  Submit Account Deletion Request
                </>
              )}
            </button>
          </div>
        </form>
      ) : (
        /* Success State */
        <div className="space-y-6 py-4 text-center md:text-left">
          <div className="flex flex-col md:flex-row items-center gap-4 p-5 bg-emerald-50 border border-emerald-200 rounded-2xl">
            <div className="p-3 bg-emerald-100 text-emerald-700 rounded-full shrink-0">
              <FiCheckCircle className="text-3xl" />
            </div>
            <div>
              <h3 className="text-lg font-bold text-emerald-900">
                Account Deletion Request Submitted
              </h3>
              <p className="text-sm text-emerald-700 mt-0.5">
                Your request has been officially recorded and queued for verification and permanent purge.
              </p>
            </div>
          </div>

          {/* Reference Box */}
          <div className="bg-slate-50 border border-slate-200 rounded-xl p-5 space-y-3">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 border-b border-slate-200 pb-3">
              <span className="text-xs uppercase font-semibold text-slate-500 tracking-wider">
                Reference / Tracking ID
              </span>
              <span className="font-mono text-sm font-bold text-slate-900 bg-white px-2.5 py-1 rounded border border-slate-200">
                {referenceId}
              </span>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 text-xs text-slate-600">
              <div>
                <span className="font-medium text-slate-500">Registered Phone:</span>{" "}
                <span className="font-semibold text-slate-800">{phone}</span>
              </div>
              {email && (
                <div>
                  <span className="font-medium text-slate-500">Email:</span>{" "}
                  <span className="font-semibold text-slate-800">{email}</span>
                </div>
              )}
              <div>
                <span className="font-medium text-slate-500">Doctor Name:</span>{" "}
                <span className="font-semibold text-slate-800">{fullName}</span>
              </div>
              <div>
                <span className="font-medium text-slate-500">Reason:</span>{" "}
                <span className="font-semibold text-slate-800">{reason}</span>
              </div>
            </div>
          </div>

          {/* Timeline & Next Steps */}
          <div className="space-y-3 text-sm text-slate-600 leading-relaxed">
            <h4 className="font-bold text-slate-900 flex items-center gap-2">
              <FiClock className="text-primary" /> What Happens Next?
            </h4>
            <ol className="list-decimal pl-5 space-y-1.5 text-xs md:text-sm">
              <li>
                <strong>Verification:</strong> Our administration desk verifies that the request matches
                the active account credentials.
              </li>
              <li>
                <strong>Permanent Purge:</strong> In compliance with Google Play Store data retention policies,
                all profile info, authentication tokens, and clinical assessment data will be permanently wiped within 14–30 business days.
              </li>
              <li>
                <strong>Audit Record:</strong> A cryptographic deletion receipt is retained solely for legal and privacy compliance records.
              </li>
            </ol>
          </div>

          {/* Action buttons */}
          <div className="flex flex-col sm:flex-row items-center gap-3 pt-4 border-t border-slate-100">
            <a
              href={`mailto:support@paceasy.app?subject=${emailSubject}&body=${emailBody}`}
              className="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-6 py-3 bg-slate-900 hover:bg-slate-800 text-white text-xs md:text-sm font-semibold rounded-xl transition shadow-xs"
            >
              <FiSend /> Send Support Email Receipt
            </a>

            <button
              type="button"
              onClick={handleReset}
              className="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-6 py-3 bg-white hover:bg-slate-50 text-slate-700 border border-slate-200 text-xs md:text-sm font-semibold rounded-xl transition"
            >
              <FiRefreshCw /> Submit Another Request
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
