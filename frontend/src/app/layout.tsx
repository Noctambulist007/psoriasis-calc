import React from 'react';
import MainLayout from '../components/MainLayout';
import './globals.css';

export const metadata = {
  title: 'Psoriasis Calc - Patient Clinical Evaluation & Scoring',
  description: 'Official AEDV Psoriasis Evaluation Suite, PASI, BSA, NAPSI, and Comorbidities Screening Platform.',
  icons: {
    icon: '/fav/favicon-32x32.png',
    shortcut: '/fav/favicon.ico',
    apple: '/fav/apple-touch-icon.png',
  },
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body style={{ margin: 0, padding: 0, backgroundColor: '#f8f6f2', fontFamily: "'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif", overflowX: 'hidden', width: '100%' }}>
        <MainLayout>{children}</MainLayout>
      </body>
    </html>
  );
}
