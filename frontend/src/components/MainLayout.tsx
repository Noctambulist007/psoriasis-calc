'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { Layout, Typography, Space, Button, Badge, Tag, Drawer } from 'antd';
import {
  CalculatorOutlined,
  BookOutlined,
  HomeOutlined,
  SafetyCertificateOutlined,
  FilePdfOutlined,
  MenuOutlined,
  RightOutlined,
  ThunderboltOutlined,
} from '@ant-design/icons';
import AntdProvider from './AntdProvider';

const { Header, Content } = Layout;
const { Text, Title } = Typography;

export default function MainLayout({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  const isActive = (path: string) => {
    if (path === '/') return pathname === '/';
    return pathname.startsWith(path);
  };

  return (
    <AntdProvider>
      <Layout style={{ minHeight: '100vh', background: '#f8f6f2', overflowX: 'hidden' }}>
        {/* ── CSS Styles ─────────────────────────────────────────── */}
        <style>{`
          .sticky-navbar {
            background: rgba(255, 255, 255, 0.88) !important;
            backdrop-filter: blur(16px) -webkit-backdrop-filter: blur(16px);
            border-bottom: 1px solid rgba(226, 220, 213, 0.8) !important;
            padding: 0 32px !important;
            display: flex !important;
            align-items: center !important;
            justify-content: space-between !important;
            position: sticky !important;
            top: 0 !important;
            z-index: 1000 !important;
            height: 70px !important;
            box-shadow: 0 4px 20px rgba(42, 35, 29, 0.05) !important;
            transition: all 0.2s ease !important;
          }

          .nav-brand-link {
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 12px;
            transition: transform 0.2s ease;
          }

          .nav-brand-link:hover {
            transform: translateY(-1px);
          }

          .nav-brand-logo {
            height: 38px;
            width: auto;
            object-fit: contain;
            filter: drop-shadow(0 2px 4px rgba(22, 119, 255, 0.15));
            transition: transform 0.25s cubic-bezier(0.175, 0.885, 0.32, 1.275);
          }

          .nav-brand-link:hover .nav-brand-logo {
            transform: scale(1.06) rotate(-2deg);
          }

          .nav-item-btn {
            height: 42px !important;
            border-radius: 10px !important;
            padding: 0 16px !important;
            font-size: 14.5px !important;
            font-weight: 500 !important;
            display: inline-flex !important;
            align-items: center !important;
            gap: 8px !important;
            transition: all 0.2s cubic-bezier(0.16, 1, 0.3, 1) !important;
            border: 1px solid transparent !important;
          }

          .nav-item-default {
            color: #555555 !important;
            background: transparent !important;
          }

          .nav-item-default:hover {
            color: #1677ff !important;
            background: rgba(22, 119, 255, 0.06) !important;
            border-color: rgba(22, 119, 255, 0.15) !important;
          }

          .nav-item-active {
            color: #1677ff !important;
            background: #e6f4ff !important;
            border-color: #91caff !important;
            font-weight: 700 !important;
            box-shadow: 0 2px 8px rgba(22, 119, 255, 0.1) !important;
          }

          .nav-calc-btn {
            height: 44px !important;
            border-radius: 10px !important;
            padding: 0 20px !important;
            font-size: 14.5px !important;
            font-weight: 700 !important;
            background: linear-gradient(135deg, #1677ff 0%, #0958d9 100%) !important;
            border: none !important;
            color: #ffffff !important;
            box-shadow: 0 4px 14px rgba(22, 119, 255, 0.3) !important;
            transition: all 0.25s cubic-bezier(0.16, 1, 0.3, 1) !important;
            display: inline-flex !important;
            align-items: center !important;
            gap: 8px !important;
          }

          .nav-calc-btn:hover {
            transform: translateY(-2px) scale(1.02) !important;
            box-shadow: 0 8px 22px rgba(22, 119, 255, 0.4) !important;
            background: linear-gradient(135deg, #4096ff 0%, #1677ff 100%) !important;
            color: #ffffff !important;
          }

          .top-announcement-bar {
            background: linear-gradient(90deg, #0a2540 0%, #1677ff 50%, #0a2540 100%);
            color: #ffffff;
            padding: 6px 16px;
            font-size: 12px;
            font-weight: 500;
            text-align: center;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            letter-spacing: 0.2px;
            overflow: hidden;
            max-width: 100vw;
            box-sizing: border-box;
          }

          @media (max-width: 768px) {
            .desktop-nav {
              display: none !important;
            }
            .mobile-menu-trigger {
              display: inline-flex !important;
            }
            .sticky-navbar {
              padding: 0 14px !important;
            }
            /* truncate brand subtitle on small screens */
            .nav-brand-link .ant-typography.ant-typography-secondary {
              display: none !important;
            }
          }

          @media (max-width: 480px) {
            .top-announcement-bar span:not(:first-child) {
              display: none !important;
            }
            .top-announcement-bar .ant-tag {
              display: none !important;
            }
            .top-announcement-bar {
              justify-content: center !important;
              font-size: 11px !important;
            }
          }

          @media (min-width: 769px) {
            .mobile-menu-trigger {
              display: none !important;
            }
          }
        `}</style>

        {/* ── Top Announcement Ticker Bar ──────────────────────── */}
        <div className="top-announcement-bar">
          <SafetyCertificateOutlined style={{ color: '#52c41a', flexShrink: 0 }} />
          <span style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>AEDV Spanish Psoriasis Group Protocol 2026</span>
          <span style={{ opacity: 0.5, flexShrink: 0 }} className="ann-dot">•</span>
          <span style={{ opacity: 0.9, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }} className="ann-extra">BSA, PASI, 10-Nail NAPSI &amp; 13 Comorbidities</span>
          <Tag color="success" style={{ margin: 0, borderRadius: 10, fontSize: 10, lineHeight: '16px', flexShrink: 0 }} className="ann-tag">
            OFFICIAL PDF
          </Tag>
        </div>

        {/* ── Navbar Header ───────────────────────────────────── */}
        <Header className="sticky-navbar">
          {/* Brand Logo & Title */}
          <Link href="/" className="nav-brand-link">
            <img src="/logo/logo.png" alt="Psoriasis Calc" className="nav-brand-logo" />
            <div style={{ display: 'flex', flexDirection: 'column' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                <Title level={4} style={{ margin: 0, color: '#1a1a2e', fontWeight: 800, fontSize: 19, letterSpacing: '-0.3px' }}>
                  Psoriasis<span style={{ color: '#1677ff' }}>Calc</span>
                </Title>
                <Tag color="blue" style={{ margin: 0, fontSize: 10, fontWeight: 700, borderRadius: 4, padding: '0 4px' }}>
                  PRO
                </Tag>
              </div>
              <Text type="secondary" style={{ fontSize: 11, lineHeight: 1, color: '#888888', fontWeight: 500 }}>
                Clinical Assessment Suite
              </Text>
            </div>
          </Link>

          {/* Desktop Navigation Items */}
          <div className="desktop-nav">
            <Space size={10}>
              <Link href="/">
                <Button
                  className={`nav-item-btn ${isActive('/') ? 'nav-item-active' : 'nav-item-default'}`}
                  icon={<HomeOutlined />}
                >
                  Home
                </Button>
              </Link>

              <Link href="/guides">
                <Button
                  className={`nav-item-btn ${isActive('/guides') ? 'nav-item-active' : 'nav-item-default'}`}
                  icon={<BookOutlined />}
                >
                  Medical Guides
                </Button>
              </Link>

              <Link href="/calculator">
                <Badge count="4-in-1" offset={[-6, 2]} style={{ backgroundColor: '#52c41a', fontWeight: 700 }}>
                  <Button className="nav-calc-btn" icon={<CalculatorOutlined />}>
                    Clinical Calculator
                    <RightOutlined style={{ fontSize: 12, marginLeft: 2 }} />
                  </Button>
                </Badge>
              </Link>
            </Space>
          </div>

          {/* Mobile Menu Trigger */}
          <Button
            className="mobile-menu-trigger"
            type="text"
            icon={<MenuOutlined style={{ fontSize: 20, color: '#1677ff' }} />}
            onClick={() => setMobileMenuOpen(true)}
          />
        </Header>

        {/* ── Mobile Drawer Navigation ─────────────────────────── */}
        <Drawer
          title={
            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <img src="/logo/logo.png" alt="Psoriasis Calc" style={{ height: 28 }} />
              <Title level={5} style={{ margin: 0, color: '#1677ff' }}>PsoriasisCalc Navigation</Title>
            </div>
          }
          placement="right"
          onClose={() => setMobileMenuOpen(false)}
          open={mobileMenuOpen}
          width={Math.min(280, typeof window !== 'undefined' ? window.innerWidth * 0.88 : 280)}
          styles={{ body: { padding: '16px 16px' } }}
        >
          <Space direction="vertical" style={{ width: '100%' }} size={16}>
            <Link href="/" onClick={() => setMobileMenuOpen(false)} style={{ display: 'block' }}>
              <Button
                block
                size="large"
                type={isActive('/') ? 'primary' : 'default'}
                icon={<HomeOutlined />}
                style={{ textAlign: 'left', height: 48, borderRadius: 10 }}
              >
                Home Page
              </Button>
            </Link>

            <Link href="/calculator" onClick={() => setMobileMenuOpen(false)} style={{ display: 'block' }}>
              <Button
                block
                size="large"
                type="primary"
                icon={<CalculatorOutlined />}
                style={{ textAlign: 'left', height: 48, borderRadius: 10, background: 'linear-gradient(135deg, #1677ff 0%, #0958d9 100%)' }}
              >
                Start Clinical Calculator
              </Button>
            </Link>

            <Link href="/guides" onClick={() => setMobileMenuOpen(false)} style={{ display: 'block' }}>
              <Button
                block
                size="large"
                type={isActive('/guides') ? 'primary' : 'default'}
                icon={<BookOutlined />}
                style={{ textAlign: 'left', height: 48, borderRadius: 10 }}
              >
                Medical Knowledge Guides
              </Button>
            </Link>

            <div style={{ marginTop: 24, padding: 16, background: '#f0f5ff', borderRadius: 12, border: '1px solid #adc6ff' }}>
              <Text strong style={{ color: '#1677ff', display: 'block', marginBottom: 4 }}>
                <ThunderboltOutlined /> Clinical Features
              </Text>
              <Text type="secondary" style={{ fontSize: 12 }}>
                BSA %, PASI regional signs, 10-finger NAPSI matrix & 13 comorbidity screenings with printable PDF.
              </Text>
            </div>
          </Space>
        </Drawer>

        {/* ── Main Content Container ───────────────────────────── */}
        <Content style={{ padding: '20px 16px', maxWidth: 1240, width: '100%', margin: '0 auto', flex: 1, boxSizing: 'border-box', overflowX: 'hidden' }}>
          {children}
        </Content>
      </Layout>
    </AntdProvider>
  );
}
