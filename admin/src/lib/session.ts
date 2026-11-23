"use client";

import { useQuery } from "@tanstack/react-query";
import { api, tokens } from "./api";
import type { User } from "./types";

/** Every admin screen needs an ADMIN account (the backend's @Roles(Role.ADMIN)). */
export type Access = "admins";

export function can(user: Pick<User, "role"> | null | undefined, access: Access = "admins") {
  return access === "admins" && user?.role === "ADMIN";
}

/** The signed-in user. The shell waits for it before rendering any screen. */
export function useMe() {
  return useQuery({
    queryKey: ["me"],
    queryFn: () => api.get<User>("auth/me"),
    enabled: typeof window !== "undefined" && !!tokens.access,
    staleTime: 5 * 60_000,
    retry: false,
  });
}

