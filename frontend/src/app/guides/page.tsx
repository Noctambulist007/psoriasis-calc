'use client';

import '../guides.css';
import React, { useEffect, useState, useMemo } from 'react';
import Link from 'next/link';
import {
  Typography,
  Input,
  Spin,
  Alert,
  Tag,
  Space,
  Row,
  Col,
  Empty,
} from 'antd';
import {
  BookOutlined,
  SearchOutlined,
  ArrowRightOutlined,
  ClockCircleOutlined,
  CalendarOutlined,
  ExperimentOutlined,
  MedicineBoxOutlined,
  SafetyCertificateOutlined,
  HeartOutlined,
  FileTextOutlined,
} from '@ant-design/icons';
import { apiClient } from '@/lib/api-client';

const { Title, Paragraph, Text } = Typography;

/* ── helpers ──────────────────────────────────────────────── */

const stripHtml = (html: string) =>
  html ? html.replace(/<[^>]*>?/gm, '') : '';

const readingTime = (html: string) => {
  const words = stripHtml(html).split(/\s+/).length;
  return Math.max(1, Math.round(words / 200));
};

const categoryIcon: Record<string, React.ReactNode> = {
  PASI:          <ExperimentOutlined />,
  BSA:           <ExperimentOutlined />,
  NAPSI:         <MedicineBoxOutlined />,
  Comorbidities: <SafetyCertificateOutlined />,
  'Patient Care':<HeartOutlined />,
  General:       <BookOutlined />,
};

const categoryColor: Record<string, string> = {
  PASI:          '#1677ff',
  BSA:           '#0958d9',
  NAPSI:         '#722ed1',
  Comorbidities: '#d46b08',
  'Patient Care':'#389e0d',
  General:       '#08979c',
};

/* ── component ────────────────────────────────────────────── */

export default function GuidesIndexPage() {
  const [loading, setLoading]   = useState(true);
  const [guides, setGuides]     = useState<any[]>([]);
  const [error, setError]       = useState<string | null>(null);
  const [search, setSearch]     = useState('');
  const [activeTag, setActiveTag] = useState<string>('All');

  useEffect(() => {
    const fetch = async () => {
      try {
        const res = await apiClient.get('/content');
        setGuides(res.data || []);
      } catch {
        setError('Failed to load guides from API.');
      } finally {
        setLoading(false);
      }
    };
    fetch();
  }, []);

  const categories = useMemo(() => {
    const cats = Array.from(new Set(guides.map((g) => g.category || 'General')));
    return ['All', ...cats];
  }, [guides]);

  const filtered = useMemo(() =>
    guides.filter((g) => {
      const matchSearch =
        g.title?.toLowerCase().includes(search.toLowerCase()) ||
        g.category?.toLowerCase().includes(search.toLowerCase()) ||
        stripHtml(g.htmlContent || '').toLowerCase().includes(search.toLowerCase());
      const matchTag = activeTag === 'All' || (g.category || 'General') === activeTag;
      return matchSearch && matchTag;
    }),
    [guides, search, activeTag],
  );

  return (
    <div style={{ paddingBottom: 80 }}>

      {/* ── Hero Banner ───────────────────────────────────────── */}
      <div className="hero-banner">
        <Space style={{ marginBottom: 14 }} wrap>
          <Tag
            icon={<SafetyCertificateOutlined />}
            style={{
              background: 'rgba(255,255,255,0.18)',
              border: '1px solid rgba(255,255,255,0.35)',
              color: '#fff',
              borderRadius: 20,
              padding: '3px 12px',
              fontSize: 12,
              fontWeight: 600,
            }}
          >
            AEDV Guidelines 2026
          </Tag>
          <Tag
            icon={<BookOutlined />}
            style={{
              background: 'rgba(255,255,255,0.12)',
              border: '1px solid rgba(255,255,255,0.28)',
              color: '#e0f0ff',
              borderRadius: 20,
              padding: '3px 12px',
              fontSize: 12,
            }}
          >
            Clinical Knowledge Base
          </Tag>
        </Space>

        <Title
          level={1}
          style={{
            color: '#ffffff',
            fontSize: 36,
            fontWeight: 700,
            margin: '0 0 12px 0',
            lineHeight: 1.25,
            position: 'relative',
            zIndex: 1,
          }}
        >
          Psoriasis Medical Guides
        </Title>

        <Paragraph
          style={{
            color: 'rgba(255,255,255,0.8)',
            fontSize: 16,
            lineHeight: 1.7,
            maxWidth: 620,
            margin: '0 0 28px 0',
            position: 'relative',
            zIndex: 1,
          }}
        >
          Clinical guidelines, PASI/NAPSI scoring tutorials, and patient care
          recommendations based on Spanish Psoriasis Group (AEDV) standards.
        </Paragraph>

        {/* Inline search in hero */}
        <div className="search-wrap" style={{ maxWidth: 480, position: 'relative', zIndex: 1 }}>
          <Input
            prefix={<SearchOutlined style={{ color: 'rgba(255,255,255,0.6)' }} />}
            placeholder="Search guides by title, topic, or category…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            allowClear
            size="large"
          />
        </div>
      </div>

      {/* ── Category Filters ──────────────────────────────────── */}
      <div style={{ marginBottom: 32, display: 'flex', flexWrap: 'wrap', gap: 10, alignItems: 'center' }}>
        <Text style={{ fontSize: 13, color: '#888', marginRight: 4 }}>Filter:</Text>
        {categories.map((cat) => (
          <button
            key={cat}
            className={`filter-chip${activeTag === cat ? ' active' : ''}`}
            onClick={() => setActiveTag(cat)}
            style={{ outline: 'none', fontFamily: 'inherit' }}
          >
            {cat !== 'All' && (
              <span style={{ color: categoryColor[cat] || '#1677ff', fontSize: 13 }}>
                {categoryIcon[cat] || <BookOutlined />}
              </span>
            )}
            {cat}
          </button>
        ))}
        {guides.length > 0 && (
          <Text style={{ marginLeft: 'auto', fontSize: 12, color: '#aaa' }}>
            {filtered.length} of {guides.length} articles
          </Text>
        )}
      </div>

      {/* ── Error ────────────────────────────────────────────── */}
      {error && (
        <Alert
          message="Could not load guides"
          description={error}
          type="error"
          showIcon
          style={{ marginBottom: 28, borderRadius: 10 }}
        />
      )}

      {/* ── Loading ───────────────────────────────────────────── */}
      {loading ? (
        <div style={{ textAlign: 'center', padding: 80 }}>
          <Spin size="large" />
          <div style={{ marginTop: 16, color: '#888', fontSize: 14 }}>
            Loading clinical guides…
          </div>
        </div>
      ) : filtered.length === 0 ? (
        <Empty
          image={Empty.PRESENTED_IMAGE_SIMPLE}
          description={
            <span style={{ color: '#aaa', fontSize: 14 }}>
              No guides found for <strong>&ldquo;{search}&rdquo;</strong>
            </span>
          }
          style={{ padding: '60px 0' }}
        />
      ) : (
        /* ── Cards Grid ────────────────────────────────────────── */
        <Row gutter={[28, 28]}>
          {filtered.map((guide, idx) => {
            const cat = guide.category || 'General';
            const accent = categoryColor[cat] || '#1677ff';
            const icon   = categoryIcon[cat]  || <BookOutlined />;
            const mins   = readingTime(guide.htmlContent || '');
            const date   = new Date(guide.updatedAt || Date.now()).toLocaleDateString('en-GB', {
              day: '2-digit', month: 'short', year: 'numeric',
            });

            return (
              <Col xs={24} sm={12} lg={8} key={guide.id || guide.slug}>
                <Link href={`/guides/${guide.slug}`} style={{ display: 'block', height: '100%', textDecoration: 'none' }}>
                  <div
                    className="guide-card"
                    style={{ animationDelay: `${idx * 0.06}s` }}
                  >

                    <div className="guide-card-body">
                      {/* Category badge */}
                      <div style={{ marginBottom: 14, display: 'flex', alignItems: 'center', gap: 8 }}>
                        <span
                          style={{
                            display: 'inline-flex',
                            alignItems: 'center',
                            gap: 5,
                            padding: '3px 10px',
                            borderRadius: 20,
                            fontSize: 11,
                            fontWeight: 600,
                            background: `${accent}18`,
                            color: accent,
                            border: `1px solid ${accent}30`,
                          }}
                        >
                          {icon} {cat}
                        </span>
                        <span style={{ marginLeft: 'auto', fontSize: 11, color: '#bbb', display: 'flex', alignItems: 'center', gap: 3 }}>
                          <ClockCircleOutlined /> {mins} min read
                        </span>
                      </div>

                      {/* Title */}
                      <Title
                        level={5}
                        style={{
                          margin: '0 0 10px 0',
                          color: '#1a1a2e',
                          fontSize: 16,
                          fontWeight: 700,
                          lineHeight: 1.4,
                        }}
                      >
                        {guide.title}
                      </Title>

                      {/* Excerpt */}
                      <Paragraph
                        style={{
                          fontSize: 13.5,
                          color: '#666',
                          lineHeight: 1.65,
                          margin: 0,
                          flex: 1,
                          display: '-webkit-box',
                          WebkitLineClamp: 3,
                          WebkitBoxOrient: 'vertical',
                          overflow: 'hidden',
                        } as any}
                      >
                        {stripHtml(guide.htmlContent || 'No summary available.').slice(0, 200)}…
                      </Paragraph>
                    </div>

                    {/* Footer */}
                    <div className="guide-card-footer">
                      <span style={{ fontSize: 11, color: '#bbb', display: 'flex', alignItems: 'center', gap: 4 }}>
                        <CalendarOutlined /> {date}
                      </span>
                      <span className="read-link">
                        Read article <ArrowRightOutlined style={{ fontSize: 11 }} />
                      </span>
                    </div>
                  </div>
                </Link>
              </Col>
            );
          })}
        </Row>
      )}
    </div>
  );
}
