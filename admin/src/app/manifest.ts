import type { MetadataRoute } from "next";

export const dynamic = "force-static";

/** Installable on a phone like an app (standalone, portrait). */
export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "PAC Easy Admin",
    short_name: "PAC Admin",
    description: "Run PAC Easy from your phone or desk.",
    start_url: "/",
    display: "standalone",
    orientation: "portrait",
    background_color: "#f9fafb",
    theme_color: "#f9fafb",
    icons: [
      { src: "/fav/web-app-manifest-192x192.png", sizes: "192x192", type: "image/png" },
      { src: "/fav/web-app-manifest-512x512.png", sizes: "512x512", type: "image/png" },
    ],
  };
}
