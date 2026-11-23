import type { Metadata, Viewport } from "next";
import { Poppins } from "next/font/google";
import "./globals.css";
import { AppProviders } from "@/components/providers/app-providers";

const poppins = Poppins({ subsets: ["latin"], weight: ["400", "500", "600"], variable: "--font-poppins", display: "swap" });

export const metadata: Metadata = {
  title: { default: "PAC Easy Admin", template: "%s · PAC Easy Admin" },
  description: "Run PAC Easy: doctors, patients, assessments, reports, guides and app releases.",
  applicationName: "PAC Easy Admin",
  appleWebApp: { capable: true, title: "PAC Admin", statusBarStyle: "default" },
  formatDetection: { telephone: false },
  robots: { index: false, follow: false },
  icons: {
    icon: [
      { url: "/fav/favicon.svg", type: "image/svg+xml" },
      { url: "/fav/favicon-96x96.png", sizes: "96x96", type: "image/png" },
    ],
    shortcut: "/fav/favicon.ico",
    apple: "/fav/apple-touch-icon.png",
  },
};

export const viewport: Viewport = {
  themeColor: "#f9fafb",
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={poppins.variable} suppressHydrationWarning>
      <body>
        <AppProviders>{children}</AppProviders>
      </body>
    </html>
  );
}
