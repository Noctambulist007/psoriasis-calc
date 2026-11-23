import type { NextConfig } from "next";

/**
 * Static export: the admin is plain HTML/JS served by Apache on cPanel (no Node process on the
 * hosting account). Security and cache headers live in public/.htaccess.
 */
const nextConfig: NextConfig = {
  output: "export",
  trailingSlash: true,
  poweredByHeader: false,
  images: { unoptimized: true },
};

export default nextConfig;
