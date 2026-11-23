"use client";

import { useQuery } from "@tanstack/react-query";
import { api } from "./api";
import type { Dashboard, PatientWithDetails } from "./types";

/**
 * Shared queries. The dashboard payload also carries the doctor list, so the Dashboard and the
 * Doctors screen read the same cache entry (one request for both).
 */
export function useDashboard() {
  return useQuery({
    queryKey: ["dashboard"],
    queryFn: () => api.get<Dashboard>("admin/dashboard"),
    refetchInterval: 60_000,
  });
}

/**
 * Hook to retrieve full list of patients with their attending doctors and visit histories.
 */
export function usePatients(search?: string, doctorId?: string) {
  return useQuery({
    queryKey: ["patients", search ?? "", doctorId ?? ""],
    queryFn: () => {
      const q = new URLSearchParams();
      if (search) q.set("search", search);
      if (doctorId) q.set("doctorId", doctorId);
      const qs = q.toString();
      return api.get<PatientWithDetails[]>(`patients${qs ? `?${qs}` : ""}`);
    },
    refetchInterval: 60_000,
  });
}
