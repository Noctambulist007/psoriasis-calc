'use client';

import React from 'react';
import Link from 'next/link';
import {
  Card,
  Row,
  Col,
  Typography,
  Button,
  Space,
  Tag,
  Divider,
  Badge,
} from 'antd';
import {
  CalculatorOutlined,
  BookOutlined,
  MedicineBoxOutlined,
  FilePdfOutlined,
  CheckCircleOutlined,
  SafetyCertificateOutlined,
  ArrowRightOutlined,
  ExperimentOutlined,
  HeartOutlined,
  ThunderboltOutlined,
  FileProtectOutlined,
  RiseOutlined,
  DiffOutlined,
  AimOutlined,
  BulbOutlined,
  UserOutlined,
  SolutionOutlined,
} from '@ant-design/icons';

const { Title, Paragraph, Text } = Typography;

export default function PatientHomePage() {
  return (
    <div style={{ paddingBottom: 60, overflowX: 'hidden', width: '100%' }}>
      {/* ── CSS Styles ─────────────────────────────────────────────── */}
      <style>{`
        @keyframes homeHeroFadeIn {
          from { opacity: 0; transform: translateY(16px); }
          to   { opacity: 1; transform: translateY(0); }
        }

        .home-hero-card {
          animation: homeHeroFadeIn 0.5s cubic-bezier(0.16, 1, 0.3, 1) both;
          background: linear-gradient(135deg, #0a2540 0%, #1677ff 50%, #2f54eb 100%);
          border-radius: 20px;
          border: none;
          padding: 40px 32px;
          color: #ffffff;
          box-shadow: 0 20px 50px rgba(10, 37, 64, 0.22);
          position: relative;
          overflow: hidden;
          margin-bottom: 40px;
        }

        .home-hero-card::before {
          content: '';
          position: absolute;
          top: -80px;
          right: -80px;
          width: 320px;
          height: 320px;
          border-radius: 50%;
          background: rgba(255, 255, 255, 0.08);
          pointer-events: none;
        }

        .home-hero-card::after {
          content: '';
          position: absolute;
          bottom: -100px;
          left: 20%;
          width: 250px;
          height: 250px;
          border-radius: 50%;
          background: rgba(255, 255, 255, 0.05);
          pointer-events: none;
        }

        .feature-card-hover {
          transition: all 0.25s cubic-bezier(0.16, 1, 0.3, 1);
          border: 1px solid #e2dcd5;
          border-radius: 14px;
          background: #ffffff;
          height: 100%;
        }

        .feature-card-hover:hover {
          transform: translateY(-6px);
          box-shadow: 0 16px 36px rgba(22, 119, 255, 0.12);
          border-color: #91caff;
        }

        .step-num-badge {
          width: 36px;
          height: 36px;
          border-radius: 50%;
          background: #1677ff;
          color: #ffffff;
          display: flex;
          align-items: center;
          justify-content: center;
          font-weight: 700;
          font-size: 16px;
          margin-bottom: 12px;
          box-shadow: 0 4px 12px rgba(22, 119, 255, 0.3);
        }

        .stat-box {
          background: rgba(255, 255, 255, 0.12);
          backdrop-filter: blur(10px);
          border: 1px solid rgba(255, 255, 255, 0.2);
          border-radius: 14px;
          padding: 16px 20px;
          text-align: center;
        }

        .cta-footer-banner {
          background: linear-gradient(135deg, #fdfbf7 0%, #f3efe8 100%);
          border: 1px solid #e2dcd5;
          border-radius: 16px;
          padding: 36px 32px;
          box-shadow: 0 8px 30px rgba(42, 35, 29, 0.05);
        }

        /* ── Mobile Responsive ────────────────────────────────── */
        @media (max-width: 768px) {
          .home-hero-card {
            padding: 26px 18px !important;
            margin-bottom: 24px !important;
            border-radius: 16px !important;
          }

          .home-hero-card .ant-space {
            flex-wrap: wrap !important;
            gap: 6px !important;
          }
          .home-hero-card .ant-tag {
            white-space: normal !important;
            font-size: 11px !important;
            padding: 2px 8px !important;
          }

          .home-hero-card h1.ant-typography {
            font-size: 26px !important;
            line-height: 1.25 !important;
          }

          /* prevent step card titles from breaking mid-word */
          .feature-card-hover .ant-typography {
            word-break: keep-all !important;
            overflow-wrap: normal !important;
            hyphens: none !important;
          }

          .feature-card-hover .ant-card-body {
            padding: 16px !important;
          }

          .stat-box {
            padding: 10px 8px !important;
          }

          .cta-footer-banner {
            padding: 22px 16px !important;
            border-radius: 14px !important;
          }

          .ant-divider {
            margin: 28px 0 !important;
          }
        }

        @media (max-width: 480px) {
          .home-hero-card {
            padding: 20px 14px !important;
          }
          .home-hero-card h1.ant-typography {
            font-size: 22px !important;
          }
          .stat-box {
            padding: 8px 6px !important;
          }
        }
      `}</style>


      {/* ── 1. Hero Banner Section ─────────────────────────────────── */}
      <div className="home-hero-card">
        <Row gutter={[32, 32]} align="middle">
          <Col xs={24} lg={15}>
            <Space style={{ marginBottom: 16 }} wrap>
              <Tag
                icon={<SafetyCertificateOutlined />}
                style={{
                  background: 'rgba(255, 255, 255, 0.2)',
                  border: '1px solid rgba(255, 255, 255, 0.4)',
                  color: '#ffffff',
                  borderRadius: 20,
                  padding: '4px 14px',
                  fontSize: 13,
                  fontWeight: 600,
                }}
              >
                AEDV Spanish Psoriasis Group Protocol 2026
              </Tag>
              <Tag
                icon={<CheckCircleOutlined />}
                style={{
                  background: 'rgba(82, 196, 26, 0.25)',
                  border: '1px solid rgba(82, 196, 26, 0.5)',
                  color: '#ffffff',
                  borderRadius: 20,
                  padding: '4px 14px',
                  fontSize: 13,
                  fontWeight: 600,
                }}
              >
                Clinical-Grade Evaluation
              </Tag>
            </Space>

            <Title
              level={1}
              style={{
                color: '#ffffff',
                fontSize: 34,
                fontWeight: 800,
                margin: '0 0 16px 0',
                lineHeight: 1.25,
              }}
            >
              Psoriasis Clinical Evaluation & Risk Screening Suite
            </Title>

            <Paragraph
              style={{
                color: 'rgba(255, 255, 255, 0.88)',
                fontSize: 16,
                lineHeight: 1.7,
                marginBottom: 28,
                maxWidth: 680,
              }}
            >
              An all-in-one clinical scoring platform designed for dermatologists, physicians, and patients. Accurately measure Body Surface Area (BSA), Psoriasis Area and Severity Index (PASI), 10-Finger NAPSI Nail Matrix/Bed involvement, and screen for 13 AEDV Comorbidities — complete with instant A4 official PDF report generation.
            </Paragraph>

            <Space wrap size="middle">
              <Link href="/calculator">
                <Button
                  type="primary"
                  size="large"
                  icon={<CalculatorOutlined />}
                  style={{
                    height: 50,
                    paddingInline: 32,
                    fontSize: 16,
                    fontWeight: 700,
                    borderRadius: 10,
                    background: '#ffffff',
                    color: '#1677ff',
                    border: 'none',
                    boxShadow: '0 8px 24px rgba(0,0,0,0.18)',
                  }}
                >
                  Launch Clinical Calculator
                </Button>
              </Link>
              <Link href="/guides">
                <Button
                  size="large"
                  icon={<BookOutlined />}
                  style={{
                    height: 50,
                    paddingInline: 24,
                    fontSize: 16,
                    fontWeight: 600,
                    borderRadius: 10,
                    background: 'rgba(255, 255, 255, 0.15)',
                    color: '#ffffff',
                    border: '1px solid rgba(255, 255, 255, 0.35)',
                    backdropFilter: 'blur(8px)',
                  }}
                >
                  Read Medical Guides
                </Button>
              </Link>
            </Space>
          </Col>

          {/* Right Highlight Stats Card */}
          <Col xs={24} lg={9}>
            <div
              style={{
                background: 'rgba(255, 255, 255, 0.1)',
                backdropFilter: 'blur(16px)',
                border: '1px solid rgba(255, 255, 255, 0.25)',
                borderRadius: 16,
                padding: '20px 16px',
              }}
            >
              <Title level={4} style={{ color: '#ffffff', margin: '0 0 16px 0', textAlign: 'center' }}>
                <ThunderboltOutlined style={{ color: '#ffec3d', marginRight: 8 }} />
                Platform Capabilities
              </Title>

              <Row gutter={[12, 12]}>
                <Col xs={12}>
                  <div className="stat-box">
                    <div style={{ color: 'rgba(255,255,255,0.75)', fontSize: 10, fontWeight: 600, letterSpacing: 0.3, marginBottom: 4, textTransform: 'uppercase' }}>Score Modules</div>
                    <div style={{ color: '#ffffff', fontWeight: 800, fontSize: 22, lineHeight: 1.2 }}>4-in-1</div>
                  </div>
                </Col>
                <Col xs={12}>
                  <div className="stat-box">
                    <div style={{ color: 'rgba(255,255,255,0.75)', fontSize: 10, fontWeight: 600, letterSpacing: 0.3, marginBottom: 4, textTransform: 'uppercase' }}>Comorbidities</div>
                    <div style={{ color: '#ffffff', fontWeight: 800, fontSize: 22, lineHeight: 1.2 }}>13 <span style={{ fontSize: 14 }}>Cat.</span></div>
                  </div>
                </Col>
                <Col xs={12}>
                  <div className="stat-box">
                    <div style={{ color: 'rgba(255,255,255,0.75)', fontSize: 10, fontWeight: 600, letterSpacing: 0.3, marginBottom: 4, textTransform: 'uppercase' }}>Nail Matrix</div>
                    <div style={{ color: '#ffffff', fontWeight: 800, fontSize: 20, lineHeight: 1.2 }}>10-Finger</div>
                  </div>
                </Col>
                <Col xs={12}>
                  <div className="stat-box">
                    <div style={{ color: 'rgba(255,255,255,0.75)', fontSize: 10, fontWeight: 600, letterSpacing: 0.3, marginBottom: 4, textTransform: 'uppercase' }}>Report Format</div>
                    <div style={{ color: '#ffffff', fontWeight: 800, fontSize: 16, lineHeight: 1.2 }}>A4 PDF</div>
                  </div>
                </Col>
              </Row>

              <div style={{ marginTop: 16, textAlign: 'center' }}>
                <Text style={{ color: 'rgba(255,255,255,0.8)', fontSize: 12 }}>
                  <FileProtectOutlined style={{ marginRight: 6 }} />
                  Automated table pagination &amp; text-wrapping PDF engine
                </Text>
              </div>
            </div>
          </Col>
        </Row>
      </div>

      {/* ── 2. What is PsoriasisCalc? Overview Section ────────────── */}
      <div style={{ marginBottom: 50, overflow: 'hidden' }}>
        <Row gutter={[{ xs: 0, sm: 16, md: 32 }, 24]} align="middle">
          <Col xs={24} md={12}>
            <Tag color="blue" style={{ marginBottom: 8 }}>EVIDENCE-BASED STANDARDS</Tag>
            <Title level={2} style={{ color: '#2a231d', marginTop: 4, marginBottom: 16, fontWeight: 700 }}>
              Standardized Psoriasis Clinical Evaluator
            </Title>
            <Paragraph style={{ color: '#666666', fontSize: 15, lineHeight: 1.8 }}>
              Psoriasis is a chronic systemic inflammatory disease that requires systematic, reproducible assessment to guide therapeutic decisions. <strong>PsoriasisCalc</strong> implements the official clinical evaluation protocols established by the <strong>Spanish Psoriasis Group (AEDV)</strong>.
            </Paragraph>
            <Paragraph style={{ color: '#666666', fontSize: 15, lineHeight: 1.8 }}>
              Whether assessing baseline disease severity prior to initiating biologic therapies or tracking treatment response targets (PASI 75 / PASI 90), our platform delivers real-time calculation, visual guidance, and printable medical documentation.
            </Paragraph>

            <Space wrap style={{ marginTop: 12 }}>
              <Badge status="processing" text={<Text strong style={{ color: '#2a231d' }}>AEDV 2026 Guidelines</Text>} />
              <Badge status="success" text={<Text strong style={{ color: '#2a231d' }}>ICD-10 Psoriasis Protocol</Text>} />
              <Badge status="warning" text={<Text strong style={{ color: '#2a231d' }}>13-Risk Factor Screening</Text>} />
            </Space>
          </Col>

          <Col xs={24} md={12}>
            <Card
              style={{
                background: '#faf9f7',
                borderColor: '#e8e2da',
                borderRadius: 16,
                padding: 0,
                overflow: 'hidden',
              }}
              styles={{ body: { padding: 8 } }}
            >
              <Row gutter={[8, 8]}>
                <Col xs={12}>
                  <Card size="small" style={{ borderRadius: 10, borderColor: '#adc6ff', background: '#f0f5ff' }}>
                    <AimOutlined style={{ fontSize: 24, color: '#1677ff', marginBottom: 6 }} />
                    <Title level={5} style={{ margin: '0 0 2px 0', color: '#1677ff', fontSize: 15 }}>BSA %</Title>
                    <Text type="secondary" style={{ fontSize: 11, lineHeight: 1.4, display: 'block' }}>Body Surface Area Severity (&lt;10% vs &gt;10%)</Text>
                  </Card>
                </Col>

                <Col xs={12}>
                  <Card size="small" style={{ borderRadius: 10, borderColor: '#b7eb8f', background: '#f6ffed' }}>
                    <RiseOutlined style={{ fontSize: 24, color: '#52c41a', marginBottom: 6 }} />
                    <Title level={5} style={{ margin: '0 0 2px 0', color: '#52c41a', fontSize: 15 }}>PASI Score</Title>
                    <Text type="secondary" style={{ fontSize: 11, lineHeight: 1.4, display: 'block' }}>Weighted Erythema, Thickness &amp; Scaling (0-72)</Text>
                  </Card>
                </Col>

                <Col xs={12}>
                  <Card size="small" style={{ borderRadius: 10, borderColor: '#efdbff', background: '#f9f0ff' }}>
                    <MedicineBoxOutlined style={{ fontSize: 24, color: '#722ed1', marginBottom: 6 }} />
                    <Title level={5} style={{ margin: '0 0 2px 0', color: '#722ed1', fontSize: 15 }}>NAPSI / 80</Title>
                    <Text type="secondary" style={{ fontSize: 11, lineHeight: 1.4, display: 'block' }}>10-Finger Nail Matrix &amp; Bed Quadrants</Text>
                  </Card>
                </Col>

                <Col xs={12}>
                  <Card size="small" style={{ borderRadius: 10, borderColor: '#ffd591', background: '#fff7e6' }}>
                    <HeartOutlined style={{ fontSize: 24, color: '#fa8c16', marginBottom: 6 }} />
                    <Title level={5} style={{ margin: '0 0 2px 0', color: '#fa8c16', fontSize: 15 }}>Comorbidities</Title>
                    <Text type="secondary" style={{ fontSize: 11, lineHeight: 1.4, display: 'block' }}>13-Category Cardiovascular &amp; Metabolic Risk</Text>
                  </Card>
                </Col>
              </Row>
            </Card>
          </Col>
        </Row>
      </div>

      <Divider style={{ margin: '40px 0' }} />

      {/* ── 3. How It Works (Step-by-Step Workflow) ────────────────── */}
      <div style={{ marginBottom: 50, overflow: 'hidden' }}>
        <div style={{ textAlign: 'center', marginBottom: 36 }}>
          <Tag color="purple">SIMPLE 5-STEP WORKFLOW</Tag>
          <Title level={2} style={{ color: '#2a231d', margin: '8px 0 12px 0', fontWeight: 700 }}>
            How PsoriasisCalc Works
          </Title>
          <Paragraph style={{ color: '#666666', fontSize: 15, maxWidth: 640, margin: '0 auto' }}>
            Follow an intuitive step-by-step clinical wizard with real-time badges, interactive guidance, and immediate report generation.
          </Paragraph>
        </div>

        <Row gutter={[{ xs: 12, md: 16 }, 16]}>
          <Col xs={24} sm={12} md={8} lg={5}>
            <Card className="feature-card-hover" styles={{ body: { padding: 20 } }}>
              <div className="step-num-badge">1</div>
              <Title level={5} style={{ color: '#2a231d', marginBottom: 8 }}>Patient Setup</Title>
              <Text type="secondary" style={{ fontSize: 13, lineHeight: 1.6, display: 'block' }}>
                Enter optional patient demographic info (Name, Gender, Assessment ID) for personalized records.
              </Text>
            </Card>
          </Col>

          <Col xs={24} sm={12} md={8} lg={5}>
            <Card className="feature-card-hover" styles={{ body: { padding: 20 } }}>
              <div className="step-num-badge" style={{ background: '#0958d9' }}>2</div>
              <Title level={5} style={{ color: '#2a231d', marginBottom: 8 }}>BSA Calculation</Title>
              <Text type="secondary" style={{ fontSize: 13, lineHeight: 1.6, display: 'block' }}>
                Assess palm area percentages for Head (10%), Trunk (30%), Arms (20%), and Legs (40%).
              </Text>
            </Card>
          </Col>

          <Col xs={24} sm={12} md={8} lg={5}>
            <Card className="feature-card-hover" styles={{ body: { padding: 20 } }}>
              <div className="step-num-badge" style={{ background: '#52c41a' }}>3</div>
              <Title level={5} style={{ color: '#2a231d', marginBottom: 8 }}>PASI Regional Signs</Title>
              <Text type="secondary" style={{ fontSize: 13, lineHeight: 1.6, display: 'block' }}>
                Grade Erythema, Thickness &amp; Scaling (0-4) with visual reference image previews.
              </Text>
            </Card>
          </Col>

          <Col xs={24} sm={12} md={12} lg={4}>
            <Card className="feature-card-hover" styles={{ body: { padding: 20 } }}>
              <div className="step-num-badge" style={{ background: '#722ed1' }}>4</div>
              <Title level={5} style={{ color: '#2a231d', marginBottom: 8 }}>NAPSI &amp; Comorbidities</Title>
              <Text type="secondary" style={{ fontSize: 13, lineHeight: 1.6, display: 'block' }}>
                Select 10-finger nail quadrant signs (A-H) and check 13 metabolic/inflammatory risk criteria.
              </Text>
            </Card>
          </Col>

          <Col xs={24} sm={12} md={12} lg={5}>
            <Card className="feature-card-hover" styles={{ body: { padding: 20 } }}>
              <div className="step-num-badge" style={{ background: '#fa8c16' }}>5</div>
              <Title level={5} style={{ color: '#2a231d', marginBottom: 8 }}>PDF Report</Title>
              <Text type="secondary" style={{ fontSize: 13, lineHeight: 1.6, display: 'block' }}>
                View scores overview and download formatted A4 multi-page official medical report.
              </Text>
            </Card>
          </Col>
        </Row>
      </div>

      <Divider style={{ margin: '40px 0' }} />

      {/* ── 4. Core Features Deep-Dive ─────────────────────────────── */}
      <div style={{ marginBottom: 50, overflow: 'hidden' }}>
        <div style={{ marginBottom: 32 }}>
          <Tag color="cyan">CORE CLINICAL MODULES</Tag>
          <Title level={2} style={{ color: '#2a231d', margin: '8px 0 0 0', fontWeight: 700 }}>
            Comprehensive Scoring Engines
          </Title>
        </div>

        <Row gutter={[{ xs: 16, md: 24 }, 24]}>
          {/* Module 1: BSA */}
          <Col xs={24} md={12} lg={6}>
            <Card className="feature-card-hover" styles={{ body: { padding: 24 } }}>
              <Space style={{ marginBottom: 12 }}>
                <Tag color="blue" icon={<ExperimentOutlined />}>BSA MODULE</Tag>
              </Space>
              <Title level={4} style={{ color: '#2a231d', marginTop: 0, marginBottom: 10 }}>
                Body Surface Area (BSA)
              </Title>
              <Paragraph style={{ color: '#666666', fontSize: 13.5, lineHeight: 1.65 }}>
                Computes overall body involvement using 4 distinct regional weighting factors (Head 10%, Trunk 30%, Arms 20%, Legs 40%). Automatically classifies disease severity as mild/moderate (&lt;10%) vs. severe (&gt;10%).
              </Paragraph>
              <Divider style={{ margin: '12px 0' }} />
              <Text type="secondary" style={{ fontSize: 12 }}>
                <CheckCircleOutlined style={{ color: '#52c41a', marginRight: 6 }} />
                Palm-area percentage method
              </Text>
            </Card>
          </Col>

          {/* Module 2: PASI */}
          <Col xs={24} md={12} lg={6}>
            <Card className="feature-card-hover" styles={{ body: { padding: 24 } }}>
              <Space style={{ marginBottom: 12 }}>
                <Tag color="green" icon={<RiseOutlined />}>PASI MODULE</Tag>
              </Space>
              <Title level={4} style={{ color: '#2a231d', marginTop: 0, marginBottom: 10 }}>
                PASI & Therapeutic Targets
              </Title>
              <Paragraph style={{ color: '#666666', fontSize: 13.5, lineHeight: 1.65 }}>
                Calculates weighted regional scores (Erythema, Induration, Scaling 0-4 and Area 0-6). Instantly computes <strong>PASI 50</strong>, <strong>PASI 75</strong>, and <strong>PASI 90</strong> target reduction scores for therapeutic response monitoring.
              </Paragraph>
              <Divider style={{ margin: '12px 0' }} />
              <Text type="secondary" style={{ fontSize: 12 }}>
                <CheckCircleOutlined style={{ color: '#52c41a', marginRight: 6 }} />
                Visual scoring assistance images
              </Text>
            </Card>
          </Col>

          {/* Module 3: NAPSI */}
          <Col xs={24} md={12} lg={6}>
            <Card className="feature-card-hover" styles={{ body: { padding: 24 } }}>
              <Space style={{ marginBottom: 12 }}>
                <Tag color="purple" icon={<MedicineBoxOutlined />}>NAPSI MODULE</Tag>
              </Space>
              <Title level={4} style={{ color: '#2a231d', marginTop: 0, marginBottom: 10 }}>
                10-Finger NAPSI Evaluator
              </Title>
              <Paragraph style={{ color: '#666666', fontSize: 13.5, lineHeight: 1.65 }}>
                Evaluates nail matrix (Pitting, Leukonychia, Red spots, Crumbling) and nail bed (Onycholysis, Oil drop, Splinter hemorrhages, Hyperkeratosis) across all 10 fingers with 0-80 scale scoring.
              </Paragraph>
              <Divider style={{ margin: '12px 0' }} />
              <Text type="secondary" style={{ fontSize: 12 }}>
                <CheckCircleOutlined style={{ color: '#52c41a', marginRight: 6 }} />
                Matrix A-D & Bed E-H quadrant matrix
              </Text>
            </Card>
          </Col>

          {/* Module 4: Comorbidities */}
          <Col xs={24} md={12} lg={6}>
            <Card className="feature-card-hover" styles={{ body: { padding: 24 } }}>
              <Space style={{ marginBottom: 12 }}>
                <Tag color="orange" icon={<SafetyCertificateOutlined />}>COMORBIDITY MODULE</Tag>
              </Space>
              <Title level={4} style={{ color: '#2a231d', marginTop: 0, marginBottom: 10 }}>
                13-Category Comorbidities
              </Title>
              <Paragraph style={{ color: '#666666', fontSize: 13.5, lineHeight: 1.65 }}>
                Screens for Psoriatic Arthritis, Obesity, Hypertension, Dyslipidemia, Glycemia, Fatty Liver, Smoking, Alcohol, IBD, Depression/Anxiety, CKD, and Cardiovascular Risk with clinical criteria popups.
              </Paragraph>
              <Divider style={{ margin: '12px 0' }} />
              <Text type="secondary" style={{ fontSize: 12 }}>
                <CheckCircleOutlined style={{ color: '#52c41a', marginRight: 6 }} />
                Specialist referral recommendations
              </Text>
            </Card>
          </Col>
        </Row>
      </div>

      <Divider style={{ margin: '40px 0' }} />

      {/* ── 5. Who Benefits / User Audiences ───────────────────────── */}
      <div style={{ marginBottom: 50 }}>
        <div style={{ textAlign: 'center', marginBottom: 32 }}>
          <Tag color="gold">DESIGNED FOR CLINICAL PRACTICE & PATIENTS</Tag>
          <Title level={2} style={{ color: '#2a231d', margin: '8px 0 0 0', fontWeight: 700 }}>
            Who Uses PsoriasisCalc?
          </Title>
        </div>

        <Row gutter={[24, 24]}>
          <Col xs={24} md={8}>
            <Card
              style={{
                borderRadius: 14,
                borderColor: '#e8e2da',
                background: '#ffffff',
                height: '100%',
              }}
            >
              <div style={{ textAlign: 'center', marginBottom: 16 }}>
                <SolutionOutlined style={{ fontSize: 36, color: '#1677ff' }} />
                <Title level={4} style={{ color: '#2a231d', marginTop: 12, marginBottom: 4 }}>
                  Dermatologists & Clinicians
                </Title>
              </div>
              <Paragraph style={{ color: '#666666', fontSize: 13.5, lineHeight: 1.65 }}>
                Standardize patient consultations, calculate complex PASI/NAPSI scores within seconds, screen systemic comorbidity risks, and attach print-ready PDF reports directly to electronic health records.
              </Paragraph>
            </Card>
          </Col>

          <Col xs={24} md={8}>
            <Card
              style={{
                borderRadius: 14,
                borderColor: '#e8e2da',
                background: '#ffffff',
                height: '100%',
              }}
            >
              <div style={{ textAlign: 'center', marginBottom: 16 }}>
                <UserOutlined style={{ fontSize: 36, color: '#52c41a' }} />
                <Title level={4} style={{ color: '#2a231d', marginTop: 12, marginBottom: 4 }}>
                  Patients & Self-Monitors
                </Title>
              </div>
              <Paragraph style={{ color: '#666666', fontSize: 13.5, lineHeight: 1.65 }}>
                Empower your treatment journey by understanding your disease extent, calculating target improvements (PASI 75/90), and sharing standardized reports with your healthcare provider.
              </Paragraph>
            </Card>
          </Col>

          <Col xs={24} md={8}>
            <Card
              style={{
                borderRadius: 14,
                borderColor: '#e8e2da',
                background: '#ffffff',
                height: '100%',
              }}
            >
              <div style={{ textAlign: 'center', marginBottom: 16 }}>
                <BulbOutlined style={{ fontSize: 36, color: '#722ed1' }} />
                <Title level={4} style={{ color: '#2a231d', marginTop: 12, marginBottom: 4 }}>
                  Clinical Researchers & Students
                </Title>
              </div>
              <Paragraph style={{ color: '#666666', fontSize: 13.5, lineHeight: 1.65 }}>
                Reference evidence-based Spanish Psoriasis Group (AEDV) guidelines, access educational guides, and utilize structured clinical evaluation formulas.
              </Paragraph>
            </Card>
          </Col>
        </Row>
      </div>

      {/* ── 6. Bottom Call to Action Banner ────────────────────────── */}
      <div className="cta-footer-banner">
        <Row justify="space-between" align="middle" gutter={[24, 24]}>
          <Col xs={24} md={16}>
            <Space style={{ marginBottom: 8 }} wrap>
              <Tag color="processing" icon={<DiffOutlined />}>OFFICIAL PDF REPORT READY</Tag>
              <Tag color="success">100% FREE &amp; CONFIDENTIAL</Tag>
            </Space>
            <Title level={3} style={{ margin: '4px 0 8px 0', color: '#2a231d', fontWeight: 700 }}>
              Ready to calculate your Psoriasis clinical scores?
            </Title>
            <Text type="secondary" style={{ fontSize: 14.5 }}>
              Begin your 5-step evaluation now — receive instant score badges, comorbidity risk summary, and printable PDF.
            </Text>
          </Col>

          <Col xs={24} md={8} style={{ textAlign: 'right' }}>
            <Link href="/calculator" style={{ display: 'block' }}>
              <Button
                type="primary"
                size="large"
                icon={<ArrowRightOutlined />}
                block
                style={{
                  height: 48,
                  paddingInline: 28,
                  fontSize: 15,
                  fontWeight: 700,
                  borderRadius: 10,
                  boxShadow: '0 6px 20px rgba(22, 119, 255, 0.25)',
                }}
              >
                Launch Calculator Now
              </Button>
            </Link>
          </Col>
        </Row>
      </div>
    </div>
  );
}
