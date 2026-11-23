import { Injectable } from '@nestjs/common';
import { PDFDocument, rgb, StandardFonts, PDFPage, PDFFont, RGB } from 'pdf-lib';
import { Semaphore } from '../../common/utils/semaphore';

export interface PdfReportData {
  assessmentId: string;
  patientName: string;
  patientMobile?: string;
  patientDob?: string;
  patientGender?: string;
  previousTreatments?: string[];
  doctorName: string;
  createdAt: Date;
  bsaTotal: number;
  bsaHead: number;
  bsaTrunk: number;
  bsaArms: number;
  bsaLegs: number;
  pasiScore: number;
  pasi50: boolean;
  pasi75: boolean;
  pasi90: boolean;
  pasiDetails?: {
    headE: number; headI: number; headD: number; headArea: number; headSubtotal: number;
    trunkE: number; trunkI: number; trunkD: number; trunkArea: number; trunkSubtotal: number;
    armsE: number; armsI: number; armsD: number; armsArea: number; armsSubtotal: number;
    legsE: number; legsI: number; legsD: number; legsArea: number; legsSubtotal: number;
  };
  napsiTotal: number;
  napsiFingerDetails?: Array<{
    fingerName: string;
    leftHandScore: string;
    rightHandScore: string;
  }>;
  comorbiditiesInput?: Record<string, any>;
  comorbiditiesRisks?: Record<string, any>;
  comorbiditiesSummary?: string[];
  notes?: string;
}

export interface LongitudinalPdfData {
  patientName: string;
  patientMobile?: string;
  patientDob?: string;
  patientGender?: string;
  category?: string;
  subcategory?: string;
  firstTreatment?: string;
  secondTreatment?: string;
  additionalTreatments?: any[];
  doctorName: string;
  doctorPhone?: string;
  doctorSpecialization?: string;
  doctorHospital?: string;
  doctorDegrees?: string;
  doctorRegNumber?: string;
  milestones: Array<{ key: string; label: string }>;
  rows: Array<{
    parameter: string;
    subparameter: string | null;
    values: string[];
  }>;
}

// ────────────────────────────────────────────────────────────────────────────
//  Internal helpers
// ────────────────────────────────────────────────────────────────────────────

const A4_W = 595.28;
const A4_H = 841.89;
const MARGIN = 40;
const CONTENT_W = A4_W - MARGIN * 2;

interface PageCtx {
  page: PDFPage;
  y: number;
}

@Injectable()
export class PdfGeneratorService {
  private readonly limiter = new Semaphore(Math.max(1, parseInt(process.env.PDF_CONCURRENCY || '2', 10) || 2));

  // ── typography helpers ──────────────────────────────────────────────────

  private sanitizeText(text: string): string {
    if (!text) return '';
    return text
      .replace(/•/g, '-')
      .replace(/≥/g, '>=')
      .replace(/≤/g, '<=')
      .replace(/º/g, ' deg')
      .replace(/[^\x00-\x7F]/g, '');
  }

  /** Wrap text into lines that fit within maxWidth at given font+size */
  private wrapText(
    text: string,
    font: PDFFont,
    fontSize: number,
    maxWidth: number,
  ): string[] {
    const words = this.sanitizeText(text).split(' ');
    const lines: string[] = [];
    let current = '';
    for (const word of words) {
      const test = current ? `${current} ${word}` : word;
      if (font.widthOfTextAtSize(test, fontSize) <= maxWidth) {
        current = test;
      } else {
        if (current) lines.push(current);
        current = word;
      }
    }
    if (current) lines.push(current);
    return lines;
  }

  /** Draw wrapped text and return new Y after last line */
  private drawWrapped(
    page: PDFPage,
    text: string,
    x: number,
    y: number,
    font: PDFFont,
    fontSize: number,
    maxWidth: number,
    color: RGB = rgb(0.15, 0.15, 0.15),
    lineHeight = 1.4,
  ): number {
    const lines = this.wrapText(text, font, fontSize, maxWidth);
    const lh = fontSize * lineHeight;
    for (const line of lines) {
      page.drawText(line, { x, y, size: fontSize, font, color });
      y -= lh;
    }
    return y;
  }

  // ── page management ──────────────────────────────────────────────────────

  private newPage(pdfDoc: PDFDocument): PageCtx {
    const page = pdfDoc.addPage([A4_W, A4_H]);
    return { page, y: A4_H - MARGIN };
  }

  /** Ensure at least `needed` pts of space; add new page if necessary */
  private ensureSpace(
    ctx: PageCtx,
    needed: number,
    pdfDoc: PDFDocument,
    fontRegular: PDFFont,
    fontBold: PDFFont,
    pageCount: { n: number },
  ): PageCtx {
    if (ctx.y - needed < MARGIN + 30) {
      this.drawPageFooter(ctx.page, fontRegular, ++pageCount.n);
      ctx = this.newPage(pdfDoc);
    }
    return ctx;
  }

  // ── drawing helpers ──────────────────────────────────────────────────────

  private drawSection(
    page: PDFPage,
    y: number,
    title: string,
    fontBold: PDFFont,
    primaryColor: RGB,
  ): number {
    page.drawText(title, { x: MARGIN, y, size: 11, font: fontBold, color: primaryColor });
    y -= 5;
    page.drawLine({
      start: { x: MARGIN, y },
      end: { x: MARGIN + CONTENT_W, y },
      thickness: 1,
      color: primaryColor,
    });
    y -= 12;
    return y;
  }

  /** Draw a full-width table with borders */
  private drawTable(
    page: PDFPage,
    y: number,
    cols: { label: string; x: number; w: number }[],
    rows: string[][],
    fontBold: PDFFont,
    fontRegular: PDFFont,
    rowHeight = 16,
    headerBg: RGB = rgb(0.88, 0.93, 0.98),
  ): number {
    const tableRight = MARGIN + CONTENT_W;
    const totalH = (rows.length + 1) * rowHeight;

    // header background
    page.drawRectangle({
      x: MARGIN,
      y: y - rowHeight + 3,
      width: CONTENT_W,
      height: rowHeight,
      color: headerBg,
    });

    // outer border
    page.drawRectangle({
      x: MARGIN,
      y: y - totalH + 3,
      width: CONTENT_W,
      height: totalH,
      borderColor: rgb(0.7, 0.7, 0.7),
      borderWidth: 0.5,
    });

    // header text — clipped to column width, no overflow
    for (const col of cols) {
      const maxW = col.w - 6;
      const labelLines = this.wrapText(col.label, fontBold, 8, maxW);
      // Only print first line of header (single row height); truncate with ellipsis if needed
      const headerLine = labelLines[0] ?? col.label;
      page.drawText(headerLine, {
        x: col.x + 3,
        y: y - 11,
        size: 8,
        font: fontBold,
        color: rgb(0.15, 0.15, 0.15),
      });
    }

    // vertical column lines
    for (let i = 1; i < cols.length; i++) {
      page.drawLine({
        start: { x: cols[i].x, y: y - totalH + 3 },
        end: { x: cols[i].x, y: y + 3 },
        thickness: 0.4,
        color: rgb(0.75, 0.75, 0.75),
      });
    }

    // horizontal row lines
    for (let r = 0; r <= rows.length; r++) {
      const lineY = y - r * rowHeight + 3;
      page.drawLine({
        start: { x: MARGIN, y: lineY },
        end: { x: tableRight, y: lineY },
        thickness: 0.4,
        color: rgb(0.8, 0.8, 0.8),
      });
    }

    // data rows
    for (let r = 0; r < rows.length; r++) {
      const rowY = y - (r + 1) * rowHeight - 8;
      const isLast = r === rows.length - 1;

      if (isLast) {
        // subtotal/total row: slightly darker bg
        page.drawRectangle({
          x: MARGIN,
          y: rowY - 2,
          width: CONTENT_W,
          height: rowHeight,
          color: rgb(0.94, 0.94, 0.94),
        });
      }

      for (let c = 0; c < cols.length; c++) {
        const cellFont = (isLast || c === 0) ? fontBold : fontRegular;
        const text = this.sanitizeText(rows[r][c] ?? '');
        page.drawText(text, {
          x: cols[c].x + 3,
          y: rowY + 3,
          size: 8.5,
          font: cellFont,
          color: rgb(0.15, 0.15, 0.15),
        });
      }
    }

    return y - totalH - 4;
  }

  private drawPageFooter(page: PDFPage, fontRegular: PDFFont, pageNum: number) {
    const footerText = `Page ${pageNum} — PAC Easy | AEDV Spanish Psoriasis Group Protocol (C)2026`;
    page.drawLine({
      start: { x: MARGIN, y: 30 },
      end: { x: A4_W - MARGIN, y: 30 },
      thickness: 0.5,
      color: rgb(0.75, 0.75, 0.75),
    });
    page.drawText(footerText, {
      x: MARGIN,
      y: 16,
      size: 7,
      font: fontRegular,
      color: rgb(0.5, 0.5, 0.5),
    });
  }

  private drawPageHeader(page: PDFPage, fontBold: PDFFont, primaryColor: RGB, subtitle: string) {
    page.drawText('PSORIASIS EVALUATION REPORT', {
      x: MARGIN,
      y: A4_H - 24,
      size: 7.5,
      font: fontBold,
      color: rgb(0.6, 0.6, 0.6),
    });
    page.drawText(subtitle, {
      x: A4_W - MARGIN - 160,
      y: A4_H - 24,
      size: 7.5,
      font: fontBold,
      color: primaryColor,
    });
    page.drawLine({
      start: { x: MARGIN, y: A4_H - 28 },
      end: { x: A4_W - MARGIN, y: A4_H - 28 },
      thickness: 0.5,
      color: rgb(0.75, 0.75, 0.75),
    });
  }

  // ── score badge helper ───────────────────────────────────────────────────

  private drawScoreBadge(
    page: PDFPage,
    x: number,
    y: number,
    label: string,
    value: string,
    fontBold: PDFFont,
    fontRegular: PDFFont,
    bgColor: RGB,
    textColor: RGB,
    w = 100,
    h = 34,
  ) {
    page.drawRectangle({ x, y, width: w, height: h, color: bgColor, borderColor: rgb(0.75, 0.75, 0.75), borderWidth: 0.5 });
    page.drawText(label, { x: x + 5, y: y + h - 13, size: 7, font: fontBold, color: rgb(0.45, 0.45, 0.45) });
    page.drawText(value, { x: x + 5, y: y + 6, size: 12, font: fontBold, color: textColor });
  }

  // ── main generator ────────────────────────────────────────────────────────

  /** Builds a single-assessment report. Concurrency-capped: pdf-lib rendering is CPU bound. */
  generateReport(data: PdfReportData): Promise<Uint8Array> {
    return this.limiter.run(() => this.buildReport(data));
  }

  generateLongitudinalPdf(data: LongitudinalPdfData): Promise<Uint8Array> {
    return this.limiter.run(() => this.buildLongitudinalPdf(data));
  }

  private async buildReport(data: PdfReportData): Promise<Uint8Array> {
    const pdfDoc = await PDFDocument.create();

    const fontRegular = await pdfDoc.embedFont(StandardFonts.Helvetica);
    const fontBold    = await pdfDoc.embedFont(StandardFonts.HelveticaBold);

    const primaryColor = rgb(0.13, 0.44, 0.72);
    const darkText     = rgb(0.15, 0.15, 0.15);
    const greenText    = rgb(0.12, 0.48, 0.12);
    const redText      = rgb(0.72, 0.16, 0.12);

    const pageCount = { n: 0 };

    // ══════════════════════════════════════════════════════════
    //  PAGE 1: Cover / Scores overview
    // ══════════════════════════════════════════════════════════
    pageCount.n = 1;
    const page1 = pdfDoc.addPage([A4_W, A4_H]);
    this.drawPageHeader(page1, fontBold, primaryColor, 'Scores Summary');
    let y = A4_H - MARGIN - 20;

    // ── Title block ─────────────────────────────────────────────────────────
    // In pdf-lib: rect y = BOTTOM-LEFT corner; top = y + height.
    // Font size 13 ascender ≈ 10pt above baseline.
    // We want the block to span from BELOW current y down 60pt.
    // So: rect bottom = y - 60, rect top = y - 60 + 72 = y + 12.
    // Title baseline = y - 12  →  ascender top ≈ y - 12 + 10 = y - 2  (inside rect ✓)
    // Subtitle baseline = y - 28  (inside rect ✓)
    // Date baseline    = y - 44  (inside rect ✓)
    const BANNER_H = 72;
    page1.drawRectangle({ x: MARGIN, y: y - 60, width: CONTENT_W, height: BANNER_H, color: primaryColor });

    // Title — safely inside banner, baseline at y-12
    this.drawWrapped(
      page1,
      'OFFICIAL PSORIASIS EVALUATION REPORT',
      MARGIN + 12, y - 12,
      fontBold, 13, CONTENT_W - 20,
      rgb(1, 1, 1), 1.3,
    );

    // Subtitle
    page1.drawText('AEDV Spanish Psoriasis Group Protocol — Clinical Scoring Summary', {
      x: MARGIN + 12,
      y: y - 30,
      size: 8,
      font: fontRegular,
      color: rgb(0.85, 0.92, 1),
    });

    // Date — right-aligned, near bottom of banner
    const dateStr = new Date(data.createdAt).toLocaleDateString('en-GB', {
      day: '2-digit', month: '2-digit', year: 'numeric',
    });
    page1.drawText(`Date: ${dateStr}`, {
      x: MARGIN + CONTENT_W - 80,
      y: y - 48,
      size: 8,
      font: fontBold,
      color: rgb(0.85, 0.92, 1),
    });

    y -= 76; // step past banner + small gap


    // ── Patient info row ───────────────────────────────────────
    page1.drawRectangle({ x: MARGIN, y: y - 38, width: CONTENT_W, height: 44, color: rgb(0.95, 0.97, 1), borderColor: rgb(0.7, 0.8, 0.9), borderWidth: 0.6 });
    // Patient name — truncate if very long to stay in left column
    const patientNameSafe = this.sanitizeText(data.patientName || '(Field left blank)');
    const nameMaxW = 150;
    const nameLines = this.wrapText(`Patient: ${patientNameSafe}`, fontBold, 9, nameMaxW);
    page1.drawText(nameLines[0] ?? `Patient: ${patientNameSafe}`, { x: MARGIN + 8, y: y - 13, size: 9, font: fontBold, color: darkText });
    page1.drawText(`Gender: ${this.sanitizeText(data.patientGender || 'Not specified')}`, { x: MARGIN + 180, y: y - 13, size: 8.5, font: fontRegular, color: darkText });
    page1.drawText(`Mobile: ${this.sanitizeText(data.patientMobile || 'N/A')}`, { x: MARGIN + 340, y: y - 13, size: 8.5, font: fontRegular, color: darkText });
    // Assessment ID: truncate to fit
    const idText = `ID: ${data.assessmentId.substring(0, 32)}`;
    page1.drawText(idText, { x: MARGIN + 8, y: y - 28, size: 7, font: fontRegular, color: rgb(0.5, 0.5, 0.5) });
    page1.drawText(`Clinician: ${this.sanitizeText((data.doctorName || 'N/A').substring(0, 30))}`, { x: MARGIN + 180, y: y - 28, size: 7, font: fontRegular, color: rgb(0.5, 0.5, 0.5) });
    const prevTx = data.previousTreatments && data.previousTreatments.length > 0 ? data.previousTreatments.join(', ') : 'None';
    page1.drawText(`Prev Tx: ${this.sanitizeText(prevTx)}`, { x: MARGIN + 340, y: y - 28, size: 7, font: fontRegular, color: rgb(0.4, 0.4, 0.6) });

    y -= 55;

    // ── Score badges (5 evenly spaced, total = CONTENT_W = 515.28) ─────────
    // Badge width: 515.28 / 5 = 103 each, with 1px gap between
    const BADGE_W = 102;
    const bsaColor  = data.bsaTotal > 10 ? redText  : greenText;
    const pasiSeverity = data.pasiScore < 10 ? greenText : data.pasiScore < 20 ? rgb(0.85, 0.5, 0) : redText;

    this.drawScoreBadge(page1, MARGIN,                  y - 34, 'Total BSA',       `${data.bsaTotal}%`,                        fontBold, fontRegular, rgb(0.94, 0.98, 0.94), bsaColor,              BADGE_W, 44);
    this.drawScoreBadge(page1, MARGIN + BADGE_W + 1,    y - 34, 'PASI Score',      `${data.pasiScore.toFixed(2)}`,              fontBold, fontRegular, rgb(0.93, 0.96, 1),     pasiSeverity,          BADGE_W, 44);
    this.drawScoreBadge(page1, MARGIN + (BADGE_W+1)*2,  y - 34, 'PASI 50 Target',  `${(data.pasiScore * 0.5).toFixed(2)}`,     fontBold, fontRegular, rgb(0.96, 0.95, 1),     primaryColor,          BADGE_W, 44);
    this.drawScoreBadge(page1, MARGIN + (BADGE_W+1)*3,  y - 34, 'PASI 75 Target',  `${(data.pasiScore * 0.25).toFixed(2)}`,    fontBold, fontRegular, rgb(0.96, 0.95, 1),     primaryColor,          BADGE_W, 44);
    this.drawScoreBadge(page1, MARGIN + (BADGE_W+1)*4,  y - 34, 'NAPSI / 80 pts',  `${data.napsiTotal}`,                        fontBold, fontRegular, rgb(0.97, 0.93, 1),     rgb(0.45, 0.12, 0.72), BADGE_W, 44);

    y -= 62;

    // ══════════════════════════════════════════════════════════
    //  SECTION: BSA
    // ══════════════════════════════════════════════════════════
    y = this.drawSection(page1, y, '1. Body Surface Area (BSA)', fontBold, primaryColor);

    y = this.drawTable(
      page1, y,
      [
        { label: 'Body Region',        x: MARGIN,       w: 120 },
        { label: 'Region Score (%)',   x: MARGIN + 120, w: 110 },
        { label: 'Weight Factor',      x: MARGIN + 230, w: 110 },
        { label: 'Contribution (%)',   x: MARGIN + 340, w: 110 },
        { label: 'Total BSA (%)',      x: MARGIN + 450, w: 65  },
      ],
      [
        ['Head & Neck',       `${data.bsaHead}%`,  '10%', `${(data.bsaHead * 0.1).toFixed(1)}%`,  ''],
        ['Trunk & Groins',    `${data.bsaTrunk}%`, '30%', `${(data.bsaTrunk * 0.3).toFixed(1)}%`, ''],
        ['Upper Limbs (Arms)',`${data.bsaArms}%`,  '20%', `${(data.bsaArms * 0.2).toFixed(1)}%`,  ''],
        ['Lower Limbs (Legs)',`${data.bsaLegs}%`,  '40%', `${(data.bsaLegs * 0.4).toFixed(1)}%`,  ''],
        ['TOTAL',             '',                   '100%', '',                                     `${data.bsaTotal}%`],
      ],
      fontBold, fontRegular,
    );

    // BSA interpretation
    const bsaInterp = data.bsaTotal > 10
      ? `BSA ${data.bsaTotal}% exceeds the 10% threshold — classified as SEVERE psoriasis.`
      : `BSA ${data.bsaTotal}% is below 10% — classified as MILD to MODERATE psoriasis.`;
    y -= 4;
    page1.drawText(this.sanitizeText(bsaInterp), { x: MARGIN, y, size: 8, font: fontRegular, color: data.bsaTotal > 10 ? redText : greenText });
    y -= 18;

    // ══════════════════════════════════════════════════════════
    //  SECTION: PASI
    // ══════════════════════════════════════════════════════════
    y = this.drawSection(page1, y, '2. Psoriasis Area and Severity Index (PASI)', fontBold, primaryColor);

    const p = data.pasiDetails ?? {
      headE: 0, headI: 0, headD: 0, headArea: 0, headSubtotal: 0,
      trunkE: 0, trunkI: 0, trunkD: 0, trunkArea: 0, trunkSubtotal: 0,
      armsE: 0, armsI: 0, armsD: 0, armsArea: 0, armsSubtotal: 0,
      legsE: 0, legsI: 0, legsD: 0, legsArea: 0, legsSubtotal: 0,
    };

    y = this.drawTable(
      page1, y,
      [
        { label: 'Feature',        x: MARGIN,       w: 110 },
        { label: 'Head & Neck',    x: MARGIN + 110, w: 110 },
        { label: 'Trunk & Groins', x: MARGIN + 220, w: 110 },
        { label: 'Arms',           x: MARGIN + 330, w: 90  },
        { label: 'Legs & Buttocks',x: MARGIN + 420, w: 95  },
      ],
      [
        ['Erythema (0-4)',   String(p.headE), String(p.trunkE), String(p.armsE), String(p.legsE)],
        ['Induration (0-4)', String(p.headI), String(p.trunkI), String(p.armsI), String(p.legsI)],
        ['Scaling (0-4)',    String(p.headD), String(p.trunkD), String(p.armsD), String(p.legsD)],
        ['Area Score (0-6)', String(p.headArea), String(p.trunkArea), String(p.armsArea), String(p.legsArea)],
        ['Subtotal (weighted)', p.headSubtotal.toFixed(2), p.trunkSubtotal.toFixed(2), p.armsSubtotal.toFixed(2), p.legsSubtotal.toFixed(2)],
      ],
      fontBold, fontRegular,
    );

    y -= 4;
    // PASI target row
    page1.drawRectangle({ x: MARGIN, y: y - 18, width: CONTENT_W, height: 22, color: rgb(0.93, 0.96, 1), borderColor: rgb(0.7, 0.8, 0.9), borderWidth: 0.4 });
    page1.drawText(`Current PASI: ${data.pasiScore.toFixed(2)}`, { x: MARGIN + 5, y: y - 11, size: 9, font: fontBold, color: primaryColor });
    page1.drawText(`PASI 50 Target: ${(data.pasiScore * 0.5).toFixed(2)}`, { x: MARGIN + 140, y: y - 11, size: 8.5, font: fontRegular, color: darkText });
    page1.drawText(`PASI 75 Target: ${(data.pasiScore * 0.25).toFixed(2)}`, { x: MARGIN + 280, y: y - 11, size: 8.5, font: fontRegular, color: darkText });
    page1.drawText(`PASI 90 Target: ${(data.pasiScore * 0.1).toFixed(2)}`, { x: MARGIN + 420, y: y - 11, size: 8.5, font: fontRegular, color: darkText });
    y -= 30;

    // ══════════════════════════════════════════════════════════
    //  SECTION: NAPSI
    // ══════════════════════════════════════════════════════════
    y = this.drawSection(page1, y, '3. Nail Psoriasis Severity Index (NAPSI)', fontBold, primaryColor);

    // NAPSI badge row
    page1.drawRectangle({ x: MARGIN, y: y - 22, width: CONTENT_W, height: 26, color: rgb(0.97, 0.93, 1), borderColor: rgb(0.75, 0.6, 0.9), borderWidth: 0.4 });
    page1.drawText(`Current NAPSI: ${data.napsiTotal} / 80 points`, { x: MARGIN + 5, y: y - 13, size: 9, font: fontBold, color: rgb(0.45, 0.12, 0.72) });
    page1.drawText(`75% Reduction Target: ${(data.napsiTotal * 0.25).toFixed(1)} points`, { x: MARGIN + 200, y: y - 13, size: 8.5, font: fontRegular, color: darkText });
    y -= 34;

    const fingerRows = data.napsiFingerDetails ?? [
      { fingerName: '1st (Thumb)',  leftHandScore: '0', rightHandScore: '0' },
      { fingerName: '2nd (Index)',  leftHandScore: '0', rightHandScore: '0' },
      { fingerName: '3rd (Middle)', leftHandScore: '0', rightHandScore: '0' },
      { fingerName: '4th (Ring)',   leftHandScore: '0', rightHandScore: '0' },
      { fingerName: '5th (Little)', leftHandScore: '0', rightHandScore: '0' },
    ];

    y = this.drawTable(
      page1, y,
      [
        { label: 'Finger',         x: MARGIN,       w: 120 },
        { label: 'Left Hand Score', x: MARGIN + 120, w: 200 },
        { label: 'Right Hand Score',x: MARGIN + 320, w: 195 },
      ],
      fingerRows.map(f => [
        this.sanitizeText(f.fingerName),
        this.sanitizeText(f.leftHandScore),
        this.sanitizeText(f.rightHandScore),
      ]),
      fontBold, fontRegular,
    );

    // Key note — wrapped across two lines so it never overflows
    y -= 4;
    y = this.drawWrapped(
      page1,
      'Key — Matrix quadrants: A=Proximal-Radial, B=Distal-Radial, C=Proximal-Ulnar, D=Distal-Ulnar. ' +
      'Nail-bed quadrants: E=Proximal-Radial, F=Distal-Radial, G=Proximal-Ulnar, H=Distal-Ulnar.',
      MARGIN, y,
      fontRegular, 6.5, CONTENT_W,
      rgb(0.45, 0.45, 0.45), 1.5,
    );
    y -= 6;

    this.drawPageFooter(page1, fontRegular, 1);

    // ══════════════════════════════════════════════════════════
    //  PAGE 2: Comorbidities
    // ══════════════════════════════════════════════════════════
    pageCount.n = 2;
    const page2 = pdfDoc.addPage([A4_W, A4_H]);
    this.drawPageHeader(page2, fontBold, primaryColor, 'Comorbidities Screening');
    let y2 = A4_H - MARGIN - 20;

    // Title
    page2.drawRectangle({ x: MARGIN, y: y2 - 22, width: CONTENT_W, height: 30, color: primaryColor });
    page2.drawText('COMORBIDITIES — Entered Clinical Values', {
      x: MARGIN + 10,
      y: y2 - 10,
      size: 12,
      font: fontBold,
      color: rgb(1, 1, 1),
    });
    y2 -= 40;

    const cInput = data.comorbiditiesInput || {};

    // Helper to draw a comorbidity section table
    const drawComorSection = (
      page: PDFPage,
      yPos: number,
      title: string,
      items: { label: string; value: string }[],
    ): number => {
      page.drawText(title, { x: MARGIN, y: yPos, size: 9.5, font: fontBold, color: primaryColor });
      yPos -= 13;

      const rows = items.map(i => [this.sanitizeText(i.label), this.sanitizeText(i.value)]);
      yPos = this.drawTable(
        page, yPos,
        [
          { label: 'Parameter', x: MARGIN, w: 340 },
          { label: 'Value',     x: MARGIN + 340, w: 175 },
        ],
        rows,
        fontBold, fontRegular, 14,
        rgb(0.9, 0.93, 0.97),
      );
      yPos -= 6;
      return yPos;
    };

    const sections: { title: string; items: { label: string; value: string }[] }[] = [
      {
        title: 'Sex & Psoriatic Arthritis (CASPAR)',
        items: [
          { label: "Patient sex",                             value: cInput.sex || 'Male' },
          { label: "PSA in treatment",                        value: cInput.psaTreated ? 'Yes' : 'No' },
          { label: "Inflammatory / peripheral joint pain",    value: cInput.psaPeripheralPain ? 'Yes' : 'No' },
          { label: "Inflammatory axial skeleton pain",        value: cInput.psaAxialPain ? 'Yes' : 'No' },
          { label: "Enthesitis (plantar fascia / Achilles)",  value: cInput.psaEnthesitis ? 'Yes' : 'No' },
          { label: "Dactylitis",                              value: cInput.psaDactylitis ? 'Yes' : 'No' },
        ],
      },
      {
        title: 'Obesity & Blood Pressure',
        items: [
          { label: "Abdominal perimeter (cm)",               value: String(cInput.abdominalPerimeter || '< 80') },
          { label: "Obesity in treatment",                   value: cInput.obesityTreated ? 'Yes' : 'No' },
          { label: "Systolic BP (>= 2 consecutive readings)", value: cInput.sbpSelect || '< 130 mmHg' },
          { label: "Diastolic BP (>= 2 consecutive readings)",value: cInput.dbpSelect || '< 85 mmHg' },
          { label: "Hypertension in treatment",              value: cInput.htaTreated ? 'Yes' : 'No' },
        ],
      },
      {
        title: 'Dyslipidemia & Cardiovascular Risk',
        items: [
          { label: "Total cholesterol >= 200 mg/dL",    value: cInput.totalCholHigh ? 'Yes' : 'No' },
          { label: "Hypercholesterolemia in treatment",  value: cInput.hypercholTreated ? 'Yes' : 'No' },
          { label: "LDL-c (mg/dL)",                     value: String(cInput.ldlSelect || '< 70') },
          { label: "HDL-c (mg/dL)",                     value: String(cInput.hdlSelect || '< 40') },
          { label: "Triglycerides (mg/dL)",              value: String(cInput.triglyceridesSelect || '< 150') },
          { label: "Ischemic CVD",                       value: cInput.cvdIschemic ? 'Yes' : 'No' },
          { label: "Cerebrovascular disease",            value: cInput.cvdCerebrovascular ? 'Yes' : 'No' },
          { label: "Peripheral arteriopathy",            value: cInput.cvdPeripheral ? 'Yes' : 'No' },
        ],
      },
      {
        title: 'Glycemia & Metabolic Syndrome',
        items: [
          { label: "HbA1c",                               value: String(cInput.hba1cSelect || '< 5.7%') },
          { label: "Fasting glycemia (mg/dL)",            value: String(cInput.fastingGlycemiaSelect || '< 100') },
          { label: "Plasma glucose >= 200 mg/dL",         value: cInput.plasmaGlucoseHigh ? 'Yes' : 'No' },
          { label: "Diabetic symptoms",                   value: cInput.diabetesSymptoms ? 'Yes' : 'No' },
          { label: "Diabetes mellitus in treatment",      value: cInput.dmTreated ? 'Yes' : 'No' },
          { label: "Metabolic syndrome in treatment",     value: cInput.metabolicTreated ? 'Yes' : 'No' },
        ],
      },
      {
        title: 'Lifestyle & Mental Health',
        items: [
          { label: "Excessive alcohol (CAGE >= 2)",          value: cInput.alcoholCage ? 'Yes' : 'No' },
          { label: "Smoker type",                            value: cInput.smokerType || 'Non-smoking' },
          { label: "Anxiety/Depression in treatment",        value: cInput.mentalTreated ? 'Yes' : 'No' },
          { label: "HADS-A >= 8 (Anxiety high risk)",        value: cInput.hadsAnxietyHigh ? 'Yes' : 'No' },
          { label: "HADS-D scale value",                     value: String(cInput.hadsDepressionSelect || '< 8') },
          { label: "Suicide ideation / death ideas",         value: cInput.suicideIdeas ? 'YES — ALERT' : 'No' },
        ],
      },
      {
        title: 'Neoplasia & Liver Health (NAFLD)',
        items: [
          { label: "Neoplasia in treatment",              value: cInput.cancerTreated ? 'Yes' : 'No' },
          { label: "Clinical suspicion (B-symptoms)",     value: cInput.cancerSuspicion ? 'Yes' : 'No' },
          { label: "NAFLD in treatment",                  value: cInput.nafldTreated ? 'Yes' : 'No' },
          { label: "Liver enzyme changes (ALT/AST/GGT)", value: cInput.liverEnzymesChanged ? 'Yes' : 'No' },
          { label: "Abdominal echo shows steatosis",      value: cInput.steatosisEcho ? 'Yes' : 'No' },
        ],
      },
      {
        title: 'IBD & Chronic Kidney Disease (CKD)',
        items: [
          { label: "IBD in treatment",                  value: cInput.ibdTreated ? 'Yes' : 'No' },
          { label: "Chronic diarrhea (>= 4 weeks)",     value: cInput.ibdChronicDiarrhea ? 'Yes' : 'No' },
          { label: "Blood in stool",                    value: cInput.ibdBloodStool ? 'Yes' : 'No' },
          { label: "Rectal pain / bleeding",            value: cInput.ibdRectalPain ? 'Yes' : 'No' },
          { label: "ACR (mg/g)",                        value: String(cInput.acrSelect || '< 30') },
          { label: "GFR < 60 mL/min",                  value: cInput.gfrLow ? 'Yes' : 'No' },
          { label: "Kidney disease in treatment",       value: cInput.kidneyTreated ? 'Yes' : 'No' },
        ],
      },
    ];

    let curPage: PDFPage = page2;
    let curY = y2;

    for (const sec of sections) {
      // How much height does this section need?
      const needed = 13 + (sec.items.length + 1) * 14 + 16;
      if (curY - needed < MARGIN + 60) {
        // Add page
        this.drawPageFooter(curPage, fontRegular, pageCount.n++);
        curPage = pdfDoc.addPage([A4_W, A4_H]);
        this.drawPageHeader(curPage, fontBold, primaryColor, 'Comorbidities (continued)');
        curY = A4_H - MARGIN - 30;
      }
      curY = drawComorSection(curPage, curY, sec.title, sec.items);
    }

    // ══════════════════════════════════════════════════════════
    //  CONCLUSIONS & RECOMMENDATIONS
    // ══════════════════════════════════════════════════════════

    const recommendations: string[] = [
      cInput.psaTreated || cInput.psaPeripheralPain || cInput.psaAxialPain
        ? 'PSORIATIC ARTHRITIS: Positive screening. Refer the patient to Rheumatology.' : '',
      cInput.nafldTreated || cInput.liverEnzymesChanged || cInput.steatosisEcho
        ? 'NON-ALCOHOLIC FATTY LIVER (NAFLD): Positive screening. Refer to Hepatology / Gastroenterology.' : '',
      cInput.ibdTreated || cInput.ibdChronicDiarrhea || cInput.ibdBloodStool
        ? 'INFLAMMATORY BOWEL DISEASE (IBD): Positive screening. Refer to Gastroenterology.' : '',
      cInput.gfrLow || cInput.kidneyTreated || (cInput.acrSelect && cInput.acrSelect !== '< 30')
        ? 'CHRONIC KIDNEY DISEASE: Positive screening. Refer to Nephrology.' : '',
      cInput.mentalTreated || cInput.hadsAnxietyHigh
        ? `ANXIETY / DEPRESSION: Positive screening. Refer to Family Doctor.${cInput.suicideIdeas ? ' SUICIDE IDEATION: Immediate psychiatry referral.' : ''}` : '',
      cInput.plasmaGlucoseHigh || cInput.diabetesSymptoms || cInput.dmTreated || (cInput.hba1cSelect && cInput.hba1cSelect !== '< 5.7%')
        ? 'GLYCEMIA / DIABETES: Positive pre-diabetes or diabetes mellitus screening. Refer to Family Doctor.' : '',
      cInput.totalCholHigh || cInput.hypercholTreated || (cInput.ldlSelect && cInput.ldlSelect !== '< 70') || cInput.htaTreated || cInput.obesityTreated
        ? 'DYSLIPIDEMIA / OBESITY / BLOOD PRESSURE: Positive screenings. Refer to Family Doctor.' : '',
      cInput.metabolicTreated ? 'METABOLIC SYNDROME: Positive screening. Refer to Family Doctor.' : '',
      cInput.cancerTreated || cInput.cancerSuspicion
        ? 'NEOPLASIA: Positive screening. Refer to Family Doctor.' : '',
      cInput.alcoholCage
        ? 'ALCOHOL CONSUMPTION: Excessive alcohol (CAGE >= 2) positive. Refer to Family Doctor.' : '',
    ].filter(Boolean);

    // Estimate height needed for conclusions
    const conclusionH = 28 + 14 + recommendations.length * 14 + 30;

    if (curY - conclusionH < MARGIN + 30) {
      this.drawPageFooter(curPage, fontRegular, pageCount.n++);
      curPage = pdfDoc.addPage([A4_W, A4_H]);
      this.drawPageHeader(curPage, fontBold, primaryColor, 'Conclusions & Recommendations');
      curY = A4_H - MARGIN - 30;
    }

    curY -= 8;
    // Draw conclusions box
    const boxH = 24 + recommendations.length * 14 + 20;
    const boxColor = recommendations.length > 0 ? rgb(1, 0.96, 0.94) : rgb(0.94, 0.99, 0.94);
    const boxBorder = recommendations.length > 0 ? rgb(0.9, 0.7, 0.6) : rgb(0.6, 0.85, 0.6);

    curPage.drawRectangle({
      x: MARGIN,
      y: curY - boxH,
      width: CONTENT_W,
      height: boxH,
      color: boxColor,
      borderColor: boxBorder,
      borderWidth: 1,
    });

    curPage.drawText('CONCLUSIONS & CLINICAL RECOMMENDATIONS', {
      x: MARGIN + 8,
      y: curY - 14,
      size: 10,
      font: fontBold,
      color: recommendations.length > 0 ? redText : greenText,
    });

    curY -= 28;

    if (recommendations.length === 0) {
      curPage.drawText('No urgent specialist referrals flagged. Routine clinical follow-up recommended.', {
        x: MARGIN + 8,
        y: curY,
        size: 8.5,
        font: fontRegular,
        color: greenText,
      });
      curY -= 14;
    } else {
      for (const rec of recommendations) {
        const lines = this.wrapText(`• ${rec}`, fontRegular, 8.5, CONTENT_W - 16);
        for (const line of lines) {
          curPage.drawText(line, {
            x: MARGIN + 8,
            y: curY,
            size: 8.5,
            font: fontRegular,
            color: darkText,
          });
          curY -= 13;
        }
      }
    }

    // ── General disclaimer ──
    curY -= 16;
    if (curY > MARGIN + 50) {
      curPage.drawLine({ start: { x: MARGIN, y: curY + 4 }, end: { x: MARGIN + CONTENT_W, y: curY + 4 }, thickness: 0.4, color: rgb(0.8, 0.8, 0.8) });
      const disclaimer = 'This report is generated by PAC Easy based on the AEDV Spanish Psoriasis Group protocol. It is intended as a clinical aid only and does not replace professional medical judgment. All recommendations should be reviewed by the treating clinician before action.';
      curY = this.drawWrapped(curPage, disclaimer, MARGIN, curY, fontRegular, 7, CONTENT_W, rgb(0.5, 0.5, 0.5));
    }

    this.drawPageFooter(curPage, fontRegular, pageCount.n);

    return pdfDoc.save({ useObjectStreams: true });
  }

  private async buildLongitudinalPdf(data: LongitudinalPdfData): Promise<Uint8Array> {
    const pdfDoc = await PDFDocument.create();
    const fontRegular = await pdfDoc.embedFont(StandardFonts.Helvetica);
    const fontBold = await pdfDoc.embedFont(StandardFonts.HelveticaBold);

    const primaryBlue = rgb(0.12, 0.45, 0.88);
    const darkTeal = rgb(0.08, 0.32, 0.48);
    const headerBg = rgb(0.92, 0.96, 0.99);
    const borderGray = rgb(0.82, 0.86, 0.90);
    const textDark = rgb(0.12, 0.15, 0.20);
    const textMuted = rgb(0.42, 0.46, 0.52);
    const altRowBg = rgb(0.97, 0.98, 1.0);

    const page = pdfDoc.addPage([A4_W, A4_H]);
    let curY = A4_H - MARGIN;

    // ── Header Banner ──
    page.drawRectangle({
      x: MARGIN,
      y: curY - 50,
      width: CONTENT_W,
      height: 50,
      color: primaryBlue,
    });

    page.drawText('PAC CAL - CLINICAL ASSESSMENT SUITE', {
      x: MARGIN + 14,
      y: curY - 20,
      size: 13,
      font: fontBold,
      color: rgb(1, 1, 1),
    });

    page.drawText('PSORIASIS LONGITUDINAL PROTOCOL REPORT (16-WEEK ENDPOINT ANALYSIS)', {
      x: MARGIN + 14,
      y: curY - 38,
      size: 9,
      font: fontRegular,
      color: rgb(0.9, 0.95, 1.0),
    });

    curY -= 65;

    // ── Patient & Doctor Cards (Side by side) ──
    const colW = (CONTENT_W - 12) / 2;
    const cardH = 92;

    // Left card: Patient
    page.drawRectangle({
      x: MARGIN,
      y: curY - cardH,
      width: colW,
      height: cardH,
      color: headerBg,
      borderColor: borderGray,
      borderWidth: 1,
    });

    page.drawText('PATIENT INFORMATION', {
      x: MARGIN + 10,
      y: curY - 14,
      size: 9,
      font: fontBold,
      color: darkTeal,
    });

    page.drawText(`Name: ${this.sanitizeText(data.patientName)}`, {
      x: MARGIN + 10,
      y: curY - 30,
      size: 8.5,
      font: fontBold,
      color: textDark,
    });

    page.drawText(`Mobile: ${this.sanitizeText(data.patientMobile || 'N/A')}  |  Gender: ${data.patientGender || 'N/A'}`, {
      x: MARGIN + 10,
      y: curY - 44,
      size: 8,
      font: fontRegular,
      color: textDark,
    });

    page.drawText(`Category: ${this.sanitizeText(data.category || 'Plaque Psoriasis')}`, {
      x: MARGIN + 10,
      y: curY - 58,
      size: 8,
      font: fontRegular,
      color: textDark,
    });

    page.drawText(`Subcategory: ${this.sanitizeText(data.subcategory || 'General')}`, {
      x: MARGIN + 10,
      y: curY - 72,
      size: 8,
      font: fontRegular,
      color: textDark,
    });

    // Right card: Doctor
    const rightX = MARGIN + colW + 12;
    page.drawRectangle({
      x: rightX,
      y: curY - cardH,
      width: colW,
      height: cardH,
      color: rgb(0.98, 0.98, 0.99),
      borderColor: borderGray,
      borderWidth: 1,
    });

    page.drawText('TREATING CLINICIAN', {
      x: rightX + 10,
      y: curY - 14,
      size: 9,
      font: fontBold,
      color: primaryBlue,
    });

    page.drawText(`Doctor: ${this.sanitizeText(data.doctorName)}`, {
      x: rightX + 10,
      y: curY - 30,
      size: 8.5,
      font: fontBold,
      color: textDark,
    });

    if (data.doctorSpecialization) {
      page.drawText(this.sanitizeText(data.doctorSpecialization), {
        x: rightX + 10,
        y: curY - 44,
        size: 8,
        font: fontRegular,
        color: textDark,
      });
    }

    if (data.doctorHospital) {
      page.drawText(this.sanitizeText(data.doctorHospital), {
        x: rightX + 10,
        y: curY - 58,
        size: 8,
        font: fontRegular,
        color: textMuted,
      });
    }

    const docExtra = [data.doctorPhone ? `Tel: ${data.doctorPhone}` : '', data.doctorRegNumber ? `Reg: ${data.doctorRegNumber}` : ''].filter(Boolean).join(' | ');
    if (docExtra) {
      page.drawText(this.sanitizeText(docExtra), {
        x: rightX + 10,
        y: curY - 72,
        size: 7.5,
        font: fontRegular,
        color: textMuted,
      });
    }

    curY -= cardH + 12;

    // ── Treatments Banner ──
    const treatH = 46;
    page.drawRectangle({
      x: MARGIN,
      y: curY - treatH,
      width: CONTENT_W,
      height: treatH,
      color: rgb(0.95, 0.97, 1.0),
      borderColor: rgb(0.75, 0.85, 0.95),
      borderWidth: 1,
    });

    page.drawText('TREATMENT PROTOCOL', {
      x: MARGIN + 10,
      y: curY - 14,
      size: 8.5,
      font: fontBold,
      color: primaryBlue,
    });

    const firstT = `First Treatment: ${this.sanitizeText(data.firstTreatment || 'None specified')}`;
    const secondT = `Second Treatment: ${this.sanitizeText(data.secondTreatment || 'None specified')}`;
    page.drawText(firstT, {
      x: MARGIN + 10,
      y: curY - 28,
      size: 8,
      font: fontRegular,
      color: textDark,
    });
    page.drawText(secondT, {
      x: MARGIN + 10,
      y: curY - 39,
      size: 8,
      font: fontRegular,
      color: textDark,
    });

    curY -= treatH + 16;

    // ── Longitudinal Milestone Comparison Table ──
    const colParamW = 165;
    const colMilestoneW = (CONTENT_W - colParamW) / 5; // 70px each
    const headerH = 24;

    // Table Header
    page.drawRectangle({
      x: MARGIN,
      y: curY - headerH,
      width: CONTENT_W,
      height: headerH,
      color: darkTeal,
    });

    page.drawText('Parameter', {
      x: MARGIN + 8,
      y: curY - 16,
      size: 8.5,
      font: fontBold,
      color: rgb(1, 1, 1),
    });

    const colTitles = ['Baseline', '4th Week', '8th Week', '12th Week', '16th Week (End)'];
    colTitles.forEach((title, idx) => {
      const colX = MARGIN + colParamW + idx * colMilestoneW;
      page.drawText(title, {
        x: colX + 4,
        y: curY - 16,
        size: 7.5,
        font: fontBold,
        color: rgb(1, 1, 1),
      });
    });

    curY -= headerH;

    // Rows
    const rowH = 24;
    data.rows.forEach((row, rIdx) => {
      const isAlt = rIdx % 2 === 1;
      const rowY = curY - rowH;

      page.drawRectangle({
        x: MARGIN,
        y: rowY,
        width: CONTENT_W,
        height: rowH,
        color: isAlt ? altRowBg : rgb(1, 1, 1),
        borderColor: borderGray,
        borderWidth: 0.5,
      });

      const label = row.subparameter ? `   ↳ ${row.subparameter}` : row.parameter;
      const isSub = !!row.subparameter;

      page.drawText(this.sanitizeText(label), {
        x: MARGIN + 8,
        y: rowY + 8,
        size: isSub ? 7.5 : 8,
        font: isSub ? fontRegular : fontBold,
        color: isSub ? textMuted : textDark,
      });

      // Values
      row.values.forEach((val, cIdx) => {
        const cellX = MARGIN + colParamW + cIdx * colMilestoneW;
        const cleanVal = this.sanitizeText(val || '-');

        page.drawText(cleanVal.length > 15 ? `${cleanVal.substring(0, 14)}...` : cleanVal, {
          x: cellX + 4,
          y: rowY + 8,
          size: 7.5,
          font: fontRegular,
          color: textDark,
        });
      });

      curY -= rowH;
    });

    curY -= 20;

    // ── Clinical Summary & Signature Box ──
    const sigH = 65;
    page.drawRectangle({
      x: MARGIN,
      y: curY - sigH,
      width: CONTENT_W,
      height: sigH,
      color: rgb(0.99, 0.99, 1.0),
      borderColor: borderGray,
      borderWidth: 1,
    });

    page.drawText('CLINICAL SUMMARY & PHYSICIAN VERIFICATION', {
      x: MARGIN + 10,
      y: curY - 14,
      size: 8.5,
      font: fontBold,
      color: darkTeal,
    });

    page.drawText('Assessment protocol performed in accordance with AEDV clinical guidelines.', {
      x: MARGIN + 10,
      y: curY - 28,
      size: 8,
      font: fontRegular,
      color: textMuted,
    });

    page.drawText('Doctor Signature: _______________________       Date: _______________', {
      x: MARGIN + 10,
      y: curY - 48,
      size: 8.5,
      font: fontBold,
      color: textDark,
    });

    // Footer
    this.drawPageFooter(page, fontRegular, 1);

    return pdfDoc.save({ useObjectStreams: true });
  }
}
