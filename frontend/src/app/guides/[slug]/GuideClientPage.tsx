'use client';


import React, { useEffect, useState, useRef } from 'react';
import Link from 'next/link';
import { Typography, Tag, Button, Spin, Alert, Breadcrumb, Space, Divider } from 'antd';
import {
  ArrowLeftOutlined,
  BookOutlined,
  CalendarOutlined,
  ClockCircleOutlined,
  ShareAltOutlined,
  PrinterOutlined,
  ExperimentOutlined,
  MedicineBoxOutlined,
  SafetyCertificateOutlined,
  HeartOutlined,
  ArrowUpOutlined,
  CheckCircleOutlined,
} from '@ant-design/icons';
import { apiClient } from '@/lib/api-client';

const { Title, Text } = Typography;

/* ── helpers ──────────────────────────────────────────────── */
const stripHtml = (html: string) => html.replace(/<[^>]*>?/gm, '');

const readingTime = (html: string) => {
  const words = stripHtml(html).split(/\s+/).length;
  return Math.max(1, Math.round(words / 200));
};

const categoryMeta: Record<string, { color: string; icon: React.ReactNode; bg: string }> = {
  PASI:          { color: '#1677ff', icon: <ExperimentOutlined />,      bg: '#e6f4ff' },
  BSA:           { color: '#0958d9', icon: <ExperimentOutlined />,      bg: '#dbeafe' },
  NAPSI:         { color: '#722ed1', icon: <MedicineBoxOutlined />,     bg: '#f0e6ff' },
  Comorbidities: { color: '#d46b08', icon: <SafetyCertificateOutlined />,bg: '#fff3e0' },
  'Patient Care':{ color: '#389e0d', icon: <HeartOutlined />,           bg: '#e8f5e9' },
  General:       { color: '#08979c', icon: <BookOutlined />,            bg: '#e0f7f9' },
};

/* ── component ────────────────────────────────────────────── */
export default function GuideArticlePage({ params }: { params: { slug: string } }) {
  const [loading, setLoading] = useState(true);
  const [guide, setGuide]     = useState<any | null>(null);
  const [error, setError]     = useState<string | null>(null);
  const [scrollPct, setScrollPct] = useState(0);
  const [showBackTop, setShowBackTop] = useState(false);
  const articleRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!params.slug) return;
    (async () => {
      try {
        const res = await apiClient.get(`/content/${params.slug}`);
        setGuide(res.data);
      } catch {
        setError('Failed to load article content.');
      } finally {
        setLoading(false);
      }
    })();
  }, [params.slug]);

  /* Reading progress bar */
  useEffect(() => {
    const onScroll = () => {
      const el = articleRef.current;
      if (!el) return;
      const rect = el.getBoundingClientRect();
      const total = el.offsetHeight - window.innerHeight;
      const scrolled = -rect.top;
      const pct = Math.max(0, Math.min(100, (scrolled / total) * 100));
      setScrollPct(pct);
      setShowBackTop(scrolled > 400);
    };
    window.addEventListener('scroll', onScroll, { passive: true });
    return () => window.removeEventListener('scroll', onScroll);
  }, []);

  /* ── Loading state ── */
  if (loading) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', minHeight: 400 }}>
        <Spin size="large" />
        <p style={{ marginTop: 16, color: '#888', fontSize: 14 }}>Loading clinical article…</p>
      </div>
    );
  }

  /* ── Error state ── */
  if (error || !guide) {
    return (
      <div style={{ padding: '40px 0', maxWidth: 560 }}>
        <Alert
          message="Article Not Found"
          description="The requested medical guide could not be loaded from the API."
          type="error"
          showIcon
          style={{ borderRadius: 10, marginBottom: 24 }}
        />
        <Link href="/guides">
          <Button icon={<ArrowLeftOutlined />} size="large">Back to All Guides</Button>
        </Link>
      </div>
    );
  }

  const cat  = guide.category || 'General';
  const meta = categoryMeta[cat] || categoryMeta['General'];
  const mins = readingTime(guide.htmlContent || '');
  const date = new Date(guide.updatedAt || Date.now()).toLocaleDateString('en-GB', {
    day: '2-digit', month: 'long', year: 'numeric',
  });

  return (
    <div ref={articleRef} style={{ paddingBottom: 80 }}>
      {/* ── Reading Progress Bar ─────────────────────────────── */}
      <div
        style={{
          position: 'fixed',
          top: 0,
          left: 0,
          height: 3,
          width: `${scrollPct}%`,
          background: `linear-gradient(90deg, ${meta.color}, #36a6ff)`,
          zIndex: 9999,
          transition: 'width 0.1s linear',
        }}
      />

      {/* ── Back to Top ─────────────────────────────────────── */}
      {showBackTop && (
        <button
          onClick={() => window.scrollTo({ top: 0, behavior: 'smooth' })}
          style={{
            position: 'fixed',
            bottom: 90,
            right: 28,
            zIndex: 1000,
            background: meta.color,
            border: 'none',
            borderRadius: '50%',
            width: 44,
            height: 44,
            color: '#fff',
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            boxShadow: '0 4px 16px rgba(0,0,0,0.18)',
            transition: 'transform 0.18s ease',
            fontSize: 16,
          }}
          title="Back to top"
        >
          <ArrowUpOutlined />
        </button>
      )}

      <style suppressHydrationWarning>{`
        /* ── Article typography ─────────────────────────────── */
        .article-body h1, .article-body h2, .article-body h3,
        .article-body h4, .article-body h5 {
          color: #1a1a2e;
          font-weight: 700;
          line-height: 1.3;
          margin: 2em 0 0.6em 0;
        }
        .article-body h1 { font-size: 2rem; }
        .article-body h2 {
          font-size: 1.4rem;
          padding-bottom: 8px;
          border-bottom: 2px solid #f0ece6;
        }
        .article-body h3 { font-size: 1.15rem; color: ${meta.color}; }
        .article-body p  {
          font-size: 16px;
          line-height: 1.85;
          color: #3d3d3d;
          margin: 0 0 1.2em 0;
        }
        .article-body ul, .article-body ol {
          padding-left: 1.4em;
          margin: 0 0 1.2em 0;
        }
        .article-body li {
          font-size: 15.5px;
          line-height: 1.8;
          color: #3d3d3d;
          margin-bottom: 6px;
        }
        .article-body strong, .article-body b { color: #1a1a2e; font-weight: 700; }
        .article-body em { font-style: italic; color: #555; }
        .article-body code {
          background: #f0f0f0;
          padding: 2px 7px;
          border-radius: 4px;
          font-size: 13.5px;
          color: #d6336c;
        }
        .article-body pre {
          background: #1a1a2e;
          color: #e8f4ff;
          padding: 18px 20px;
          border-radius: 10px;
          overflow-x: auto;
          font-size: 13.5px;
          line-height: 1.7;
          margin: 0 0 1.4em 0;
        }
        .article-body blockquote {
          border-left: 4px solid ${meta.color};
          background: ${meta.bg};
          margin: 0 0 1.4em 0;
          padding: 14px 20px;
          border-radius: 0 8px 8px 0;
          color: #555;
          font-style: italic;
          font-size: 15.5px;
        }
        .article-body table {
          width: 100%;
          border-collapse: collapse;
          margin: 0 0 1.4em 0;
          font-size: 14.5px;
          border-radius: 8px;
          overflow: hidden;
          box-shadow: 0 1px 4px rgba(0,0,0,0.06);
        }
        .article-body thead { background: ${meta.color}; color: #fff; }
        .article-body th {
          padding: 10px 14px;
          font-weight: 600;
          text-align: left;
          color: #fff;
        }
        .article-body td {
          padding: 9px 14px;
          border-bottom: 1px solid #f0ece6;
          color: #3d3d3d;
        }
        .article-body tbody tr:nth-child(even) { background: #faf9f7; }
        .article-body tbody tr:hover { background: ${meta.bg}; }
        .article-body a {
          color: ${meta.color};
          text-decoration: underline;
          text-underline-offset: 3px;
        }
        .article-body img {
          max-width: 100%;
          border-radius: 10px;
          box-shadow: 0 4px 16px rgba(0,0,0,0.1);
          margin: 8px 0 16px 0;
        }
        .article-body hr {
          border: none;
          border-top: 1px solid #e8e2da;
          margin: 2em 0;
        }
      `}</style>

      {/* ── Breadcrumb ───────────────────────────────────────── */}
      <Breadcrumb
        style={{ marginBottom: 24, fontSize: 13 }}
        items={[
          { title: <Link href="/">Home</Link> },
          { title: <Link href="/guides">Medical Guides</Link> },
          { title: <span style={{ color: '#666' }}>{guide.title}</span> },
        ]}
      />

      {/* ── Article Hero ─────────────────────────────────────── */}
      <div
        style={{
          background: `linear-gradient(135deg, ${meta.bg} 0%, #ffffff 100%)`,
          border: `1px solid ${meta.color}28`,
          borderRadius: 16,
          padding: '36px 40px',
          marginBottom: 32,
          position: 'relative',
          overflow: 'hidden',
        }}
      >
        {/* decorative circle */}
        <div style={{
          position: 'absolute', top: -40, right: -40,
          width: 200, height: 200, borderRadius: '50%',
          background: `${meta.color}0d`,
        }} />

        <Space direction="vertical" size={12} style={{ position: 'relative', zIndex: 1, width: '100%' }}>
          <Space wrap>
            <span
              style={{
                display: 'inline-flex', alignItems: 'center', gap: 6,
                padding: '5px 14px', borderRadius: 20,
                fontSize: 12, fontWeight: 700,
                background: meta.color, color: '#fff',
              }}
            >
              {meta.icon} {cat}
            </span>
            <span style={{ display: 'inline-flex', alignItems: 'center', gap: 5, color: '#888', fontSize: 13 }}>
              <ClockCircleOutlined /> {mins} min read
            </span>
            <span style={{ display: 'inline-flex', alignItems: 'center', gap: 5, color: '#888', fontSize: 13 }}>
              <CalendarOutlined /> {date}
            </span>
          </Space>

          <Title
            level={1}
            style={{
              margin: '4px 0 0 0',
              color: '#1a1a2e',
              fontSize: 30,
              fontWeight: 800,
              lineHeight: 1.3,
            }}
          >
            {guide.title}
          </Title>

          {guide.htmlContent && (
            <Text
              style={{
                fontSize: 15.5,
                color: '#666',
                lineHeight: 1.65,
                display: 'block',
                maxWidth: 700,
              }}
            >
              {stripHtml(guide.htmlContent).slice(0, 180).trim()}…
            </Text>
          )}
        </Space>
      </div>

      {/* ── Content area (2-col on wide screens) ─────────────── */}
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>

        {/* ── Main article ─────────────────────────────────── */}
        <div
          style={{
            flex: 1,
            minWidth: 0,
            background: '#ffffff',
            border: '1px solid #e8e2da',
            borderRadius: 14,
            padding: '36px 40px',
          }}
        >
          {/* Action bar */}
          <div
            style={{
              display: 'flex', alignItems: 'center', justifyContent: 'space-between',
              flexWrap: 'wrap', gap: 10, marginBottom: 28,
              paddingBottom: 18, borderBottom: '1px solid #f0ece6',
            }}
          >
            <Link href="/guides">
              <Button icon={<ArrowLeftOutlined />} style={{ borderRadius: 8 }}>
                All Guides
              </Button>
            </Link>
            <Space>
              <Button
                icon={<PrinterOutlined />}
                style={{ borderRadius: 8 }}
                onClick={() => window.print()}
              >
                Print
              </Button>
              <Button
                icon={<ShareAltOutlined />}
                style={{ borderRadius: 8 }}
                onClick={() => {
                  if (navigator.share) {
                    navigator.share({ title: guide.title, url: window.location.href });
                  } else {
                    navigator.clipboard.writeText(window.location.href);
                  }
                }}
              >
                Share
              </Button>
            </Space>
          </div>

          {/* HTML content */}
          <div
            className="article-body"
            dangerouslySetInnerHTML={{ __html: guide.htmlContent || '<p>No content available.</p>' }}
          />

          {/* Footer actions */}
          <Divider style={{ margin: '36px 0 24px 0' }} />
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: 12 }}>
            <Link href="/guides">
              <Button icon={<ArrowLeftOutlined />} style={{ borderRadius: 8 }}>
                Back to Guides
              </Button>
            </Link>
            <Link href="/calculator">
              <Button type="primary" style={{ borderRadius: 8, background: meta.color, borderColor: meta.color }}>
                <CheckCircleOutlined /> Use the Clinical Calculator
              </Button>
            </Link>
          </div>
        </div>

        {/* ── Sidebar ──────────────────────────────────────── */}
        <div style={{ width: 240, flexShrink: 0, display: 'none', position: 'sticky', top: 80 }} className="guide-sidebar">
          {/* Article Info */}
          <div
            style={{
              background: meta.bg,
              border: `1px solid ${meta.color}28`,
              borderRadius: 12,
              padding: 20,
              marginBottom: 16,
            }}
          >
            <Text strong style={{ fontSize: 11, color: '#999', letterSpacing: 0.8, textTransform: 'uppercase', display: 'block', marginBottom: 12 }}>
              Article Info
            </Text>
            <Space direction="vertical" size={10} style={{ width: '100%' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <span style={{ color: meta.color }}>{meta.icon}</span>
                <Text style={{ fontSize: 13 }}>{cat}</Text>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <ClockCircleOutlined style={{ color: meta.color }} />
                <Text style={{ fontSize: 13 }}>{mins} min read</Text>
              </div>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <CalendarOutlined style={{ color: meta.color }} />
                <Text style={{ fontSize: 12, color: '#888' }}>{date}</Text>
              </div>
            </Space>
          </div>

          {/* CTA box */}
          <div
            style={{
              background: 'linear-gradient(135deg, #0a2540 0%, #1677ff 100%)',
              borderRadius: 12,
              padding: 20,
              color: '#fff',
            }}
          >
            <div style={{ fontSize: 20, marginBottom: 8 }}>🩺</div>
            <Text strong style={{ color: '#fff', display: 'block', marginBottom: 8, fontSize: 14 }}>
              Ready to calculate?
            </Text>
            <Text style={{ color: 'rgba(255,255,255,0.75)', fontSize: 12.5, display: 'block', marginBottom: 14, lineHeight: 1.6 }}>
              Use our clinical PASI, BSA & NAPSI calculator for your next assessment.
            </Text>
            <Link href="/calculator">
              <button style={{
                width: '100%', padding: '8px 0', borderRadius: 8,
                background: '#fff', color: '#1677ff', border: 'none',
                fontWeight: 700, fontSize: 13, cursor: 'pointer',
              }}>
                Launch Calculator →
              </button>
            </Link>
          </div>
        </div>
      </div>
    </div>
  );
}
