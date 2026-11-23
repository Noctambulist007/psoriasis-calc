import { Injectable, Logger } from "@nestjs/common";
import { InjectDataSource, InjectRepository } from "@nestjs/typeorm";
import { DataSource, Repository } from "typeorm";
import { BsaCalculatorService } from "../common/services/bsa-calculator.service";
import { ComorbidityEngineService } from "../common/services/comorbidity-engine.service";
import { NapsiCalculatorService } from "../common/services/napsi-calculator.service";
import { PasiCalculatorService, PasiInput } from "../common/services/pasi-calculator.service";
import { Assessment, Gender, GuestSession, Patient, Report, User } from "../database/entities";
import { Role } from "../common/enums/role.enum";
import { TtlCache } from "../common/utils/ttl-cache";
import { PdfGeneratorService } from "../reports/services/pdf-generator.service";
import { CalculateGuestDto } from "./dto/calculate-guest.dto";
import { GuestStartDto } from "./dto/guest-start.dto";
import {
  derivePgaFromPasi,
  deriveDermoscopicVascular,
  deriveDermoscopicScale,
  deriveDermoscopicBackground,
  deriveDermoscopicAdditional,
  deriveDlqiFromPasi,
} from "../common/utils/clinical-derivations";
import { UAParser } from "ua-parser-js";

function parseUserAgent(ua: string): {
  deviceType: 'Desktop' | 'Mobile' | 'Tablet';
  platform: string;
  browser: string;
  model: string;
} {
  if (!ua || ua === 'Unknown') {
    return {
      deviceType: 'Desktop',
      platform: 'Desktop',
      browser: 'Unknown Browser',
      model: 'Unknown Device',
    };
  }

  const parser = new UAParser(ua);
  const result = parser.getResult();

  // 1. Device Type
  let deviceType: 'Desktop' | 'Mobile' | 'Tablet' = 'Desktop';
  const parsedType = result.device.type;

  if (parsedType === 'mobile') {
    deviceType = 'Mobile';
  } else if (parsedType === 'tablet') {
    deviceType = 'Tablet';
  } else if (/Mobile|iP(hone|od)|Android/i.test(ua)) {
    deviceType = 'Mobile';
  }

  // 2. OS / Platform
  const osName = result.os.name || 'Unknown OS';
  const osVersion = result.os.version ? ` ${result.os.version}` : '';
  const platform = `${osName}${osVersion}`.trim();

  // 3. Browser
  const browserName = result.browser.name || 'Browser';
  const browserVersion = result.browser.major || result.browser.version || '';
  const browser = `${browserName}${browserVersion ? ` ${browserVersion}` : ''}`.trim();

  // 4. Model & Vendor
  const vendor = result.device.vendor || '';
  let model = result.device.model || '';
  if (!model) {
    if (osName.includes('Mac')) model = 'Macintosh';
    else if (osName.includes('Windows')) model = 'Windows PC';
    else if (osName.includes('iOS')) model = 'iPhone / iPad';
    else if (osName.includes('Android')) model = 'Android Device';
    else model = 'PC';
  }

  return {
    deviceType,
    platform,
    browser,
    model: vendor ? `${vendor} ${model}` : model,
  };
}

function isPrivateOrLocalIp(ip: string): boolean {
  return (
    !ip ||
    ip === '127.0.0.1' ||
    ip === '::1' ||
    ip === 'localhost' ||
    ip.startsWith('192.168.') ||
    ip.startsWith('10.') ||
    /^172\.(1[6-9]|2\d|3[01])\./.test(ip) ||
    ip.startsWith('fc') ||
    ip.startsWith('fd') ||
    ip.startsWith('fe80:')
  );
}

// ip-api.com free tier allows 45 req/min; cache per IP (including misses) to stay well under it.
const geoCache = new TtlCache<Record<string, any> | null>(6 * 60 * 60 * 1000, 5000);

async function lookupIpGeo(ip: string): Promise<Record<string, any> | null> {
  if (isPrivateOrLocalIp(ip)) {
    return {
      city: 'Local Network',
      country: 'Localhost',
      countryCode: 'LOCAL',
      ip: ip || '127.0.0.1',
      isLocal: true,
    };
  }

  return geoCache.wrap(ip, async () => {
    try {
      const res = await fetch(`http://ip-api.com/json/${encodeURIComponent(ip)}`, {
        signal: AbortSignal.timeout(2500),
      });
      if (!res.ok) return null;
      const data: any = await res.json();
      if (data?.status !== 'success') return null;
      return {
        city: data.city,
        region: data.regionName || data.region,
        country: data.country,
        countryCode: data.countryCode,
        latitude: data.lat,
        longitude: data.lon,
        isp: data.isp,
        ip: data.query || ip,
        isLocal: false,
      };
    } catch {
      return null;
    }
  });
}

@Injectable()
export class GuestService {
  private readonly logger = new Logger(GuestService.name);

  // Fallback owner for anonymous web calculations; looked up at most once per 5 minutes.
  private readonly fallbackOwner = new TtlCache<string | null>(5 * 60 * 1000, 1);

  constructor(
    @InjectDataSource() private readonly dataSource: DataSource,
    @InjectRepository(GuestSession) private readonly sessions: Repository<GuestSession>,
    @InjectRepository(Patient) private readonly patients: Repository<Patient>,
    @InjectRepository(User) private readonly users: Repository<User>,
    private bsaCalculator: BsaCalculatorService,
    private pasiCalculator: PasiCalculatorService,
    private napsiCalculator: NapsiCalculatorService,
    private comorbidityEngine: ComorbidityEngineService,
    private pdfGenerator: PdfGeneratorService,
  ) {}

  async startSession(ipAddress: string, userAgent: string, dto: GuestStartDto) {
    const parsedUa = parseUserAgent(userAgent);

    const combinedDeviceInfo = {
      deviceType: dto.deviceInfo?.deviceType || parsedUa.deviceType,
      platform: dto.deviceInfo?.platform || parsedUa.platform,
      browser: dto.deviceInfo?.browser || parsedUa.browser,
      model: dto.deviceInfo?.model || parsedUa.model,
      vendor: dto.deviceInfo?.vendor || undefined,
      screen: dto.deviceInfo?.screen || undefined,
      language: dto.deviceInfo?.language || undefined,
      userAgent: userAgent,
    };

    const clientGeo = dto.geoLocation;
    const session = await this.sessions.save(
      this.sessions.create({
        ipAddress: truncate(ipAddress || '127.0.0.1', 191),
        userAgent: truncate(userAgent || 'Unknown', 191),
        deviceInfo: combinedDeviceInfo,
        geoLocation: clientGeo ?? null,
      }),
    );

    // Geo enrichment is best-effort and must not hold the request open.
    if (!clientGeo || !clientGeo.city) {
      this.enrichSessionGeo(session.id, ipAddress, clientGeo);
    }

    return {
      sessionId: session.id,
      createdAt: session.createdAt,
    };
  }

  async calculate(
    dto: CalculateGuestDto,
    ipAddress?: string,
    userAgent?: string,
    userId?: string,
  ) {
    // 1. Session tracking (increment if exists, or auto-create guest session)
    let sessionId: string | undefined;
    if (dto.sessionId) {
      const result = await this.sessions.increment({ id: dto.sessionId }, 'assessmentsMade', 1);
      if (result.affected) sessionId = dto.sessionId;
    }

    if (!sessionId && (ipAddress || userAgent)) {
      try {
        const created = await this.sessions.save(
          this.sessions.create({
            ipAddress: truncate(ipAddress || '127.0.0.1', 191),
            userAgent: truncate(userAgent || 'Unknown', 191),
            deviceInfo: parseUserAgent(userAgent || ''),
            geoLocation: null,
            assessmentsMade: 1,
          }),
        );
        sessionId = created.id;
        this.enrichSessionGeo(created.id, ipAddress || '');
      } catch (err) {
        this.logger.error('Failed to auto-create guest session during calculation', err as any);
      }
    }

    // ────────────────────────────────────────────────────
    //  Transform frontend payload to match calculator interfaces
    // ────────────────────────────────────────────────────

    // BSA: Frontend sends { head, trunk, arms, legs } (0-1 fraction of region)
    // BsaInput expects { bsaHead, bsaTrunk, bsaArms, bsaLegs } (0-10, 0-30, 0-20, 0-40 percentage points)
    const bsaRaw: any = dto.bsa || {};
    const bsa = this.bsaCalculator.calculate({
      bsaHead: bsaRaw.head !== undefined ? (bsaRaw.head <= 1.0 ? bsaRaw.head * 10 : bsaRaw.head) : bsaRaw.bsaHead,
      bsaTrunk: bsaRaw.trunk !== undefined ? (bsaRaw.trunk <= 1.0 ? bsaRaw.trunk * 30 : bsaRaw.trunk) : bsaRaw.bsaTrunk,
      bsaArms: bsaRaw.arms !== undefined ? (bsaRaw.arms <= 1.0 ? bsaRaw.arms * 20 : bsaRaw.arms) : bsaRaw.bsaArms,
      bsaLegs: bsaRaw.legs !== undefined ? (bsaRaw.legs <= 1.0 ? bsaRaw.legs * 40 : bsaRaw.legs) : bsaRaw.bsaLegs,
    });

    // PASI: Robust normalization for head/trunk/arms/legs and area/areaScore
    const defaultRegion = {
      erythema: 0,
      induration: 0,
      desquamation: 0,
      areaScore: 0,
    };
    const normalizeRegion = (r: any) => {
      if (!r) return defaultRegion;
      return {
        erythema: r.erythema || 0,
        induration: r.induration || 0,
        desquamation: r.desquamation || 0,
        areaScore: r.areaScore !== undefined ? r.areaScore : (r.area !== undefined ? r.area : 0),
      };
    };
    const pasiRaw: any = dto.pasi || {};
    const pasiInput: PasiInput = {
      head: normalizeRegion(pasiRaw.head),
      trunk: normalizeRegion(pasiRaw.trunk),
      arms: normalizeRegion(pasiRaw.arms || pasiRaw.upperLimbs),
      legs: normalizeRegion(pasiRaw.legs || pasiRaw.lowerLimbs),
    };
    const pasi = this.pasiCalculator.calculate(pasiInput);

    // NAPSI: Frontend sends { nails: [{ fingerIndex, totalScore, matrix: {A,B,C,D}, bed: {E,F,G,H} }] }
    // NapsiInput expects { nails: [{ fingerIndex, quadrants: [{ matrixPitting, ... }] }] }
    const rawNails = dto.napsi?.nails || [];
    const napsiInput = {
      nails: rawNails.map((nail: any) => {
        const quadrants: any[] = [];
        const matrixMap: Record<string, string> = {
          A: "matrixPitting",
          B: "matrixLeukonychia",
          C: "matrixCrumbling",
          D: "matrixRedSpotsLunula",
        };
        const bedMap: Record<string, string> = {
          E: "bedOnycholysis",
          F: "bedSalmonPatch",
          G: "bedSubungualHyperkeratosis",
          H: "bedSplinterHemorrhages",
        };

        for (const [qCode, prop] of Object.entries(matrixMap)) {
          if (nail.matrix?.[qCode]) {
            quadrants.push({ [prop]: true });
          }
        }
        for (const [qCode, prop] of Object.entries(bedMap)) {
          if (nail.bed?.[qCode]) {
            quadrants.push({ [prop]: true });
          }
        }

        return {
          fingerIndex: nail.fingerIndex || 0,
          quadrants:
            quadrants.length > 0 ? quadrants : [{ matrixPitting: false }],
        };
      }),
    };
    const napsi = this.napsiCalculator.calculate(napsiInput);

    // Comorbidities: Frontend sends flat properties, ComorbidityInput expects nested structure
    const rawComor: any = dto.comorbidities || {};
    const comorbidityInput = {
      gender:
        rawComor.sex === "Female"
          ? ("FEMALE" as const)
          : rawComor.sex === "Male"
            ? ("MALE" as const)
            : undefined,
      weightKg: rawComor.weightKg,
      heightCm: rawComor.heightCm,
      waistCircumferenceCm:
        rawComor.waistCircumferenceCm ||
        (rawComor.abdominalPerimeter
          ? parseInt(rawComor.abdominalPerimeter)
          : undefined),
      sbp: rawComor.sbp,
      dbp: rawComor.dbp,
      isOnHypertensionTreatment:
        rawComor.htaTreated || rawComor.isOnHypertensionTreatment,
      totalCholesterol: rawComor.totalCholHigh
        ? 200
        : rawComor.totalCholesterol || undefined,
      ldlCholesterol: rawComor.ldlSelect
        ? parseInt(rawComor.ldlSelect) || undefined
        : rawComor.ldlCholesterol || undefined,
      hdlCholesterol: rawComor.hdlSelect
        ? parseInt(rawComor.hdlSelect) || undefined
        : rawComor.hdlCholesterol || undefined,
      triglycerides: rawComor.triglyceridesSelect
        ? parseInt(rawComor.triglyceridesSelect) || undefined
        : rawComor.triglycerides || undefined,
      isOnDyslipidemiaTreatment:
        rawComor.hypercholTreated || rawComor.isOnDyslipidemiaTreatment,
      fastingGlucose: rawComor.fastingGlycemiaSelect
        ? parseInt(rawComor.fastingGlycemiaSelect) || undefined
        : rawComor.fastingGlucose || undefined,
      hbA1c: rawComor.hba1cSelect || rawComor.hbA1c,
      randomGlucose: rawComor.plasmaGlucoseHigh
        ? 200
        : rawComor.randomGlucose || undefined,
      hasDiabetesClassicSymptoms:
        rawComor.diabetesSymptoms || rawComor.hasDiabetesClassicSymptoms,
      isOnDiabetesTreatment:
        rawComor.dmTreated || rawComor.isOnDiabetesTreatment,
      psoriaticArthritis: {
        inflammatoryPeripheralJointPain:
          rawComor.jointPain ||
          rawComor.psaPeripheralPain ||
          rawComor.psoriaticArthritis?.inflammatoryPeripheralJointPain,
        inflammatoryAxialPain:
          rawComor.psaAxialPain ||
          rawComor.psoriaticArthritis?.inflammatoryAxialPain,
        enthesitis:
          rawComor.psaEnthesitis || rawComor.psoriaticArthritis?.enthesitis,
        dactylitis:
          rawComor.psaDactylitis || rawComor.psoriaticArthritis?.dactylitis,
      },
      drinksAlcoholDaily: rawComor.drinksAlcoholDaily,
      cage: rawComor.cage || {
        cutDown: rawComor.alcoholCage,
        annoyedByCriticism: rawComor.alcoholCage,
        guiltyAboutDrinking: rawComor.alcoholCage,
        eyeOpener: rawComor.alcoholCage,
      },
      tobaccoStatus:
        rawComor.smokerType === "Smoker"
          ? ("CURRENT" as const)
          : rawComor.smokerType === "Former smoker"
            ? ("FORMER" as const)
            : ("NEVER" as const),
      hadsAnxietyScore: rawComor.hadsAnxietyHigh ? 8 : 0,
      hadsDepressionScore: rawComor.hadsDepressionSelect
        ? parseInt(rawComor.hadsDepressionSelect) || 0
        : 0,
      nonMelanomaSkinCancer:
        rawComor.cancerSuspicion || rawComor.nonMelanomaSkinCancer,
      lymphomaSymptoms: rawComor.cancerSuspicion || rawComor.lymphomaSymptoms,
      elevatedLiverEnzymes2Determinations:
        rawComor.liverEnzymesChanged ||
        rawComor.elevatedLiverEnzymes2Determinations,
      ibdSymptoms: rawComor.ibdChronicDiarrhea || rawComor.ibdSymptoms,
    };
    const comorbidityRisks = this.comorbidityEngine.evaluate(comorbidityInput);

    // ────────────────────────────────────────────────────
    //  Build PASI details for PDF
    // ────────────────────────────────────────────────────
    const pasiDetails = {
      headE: pasiInput.head?.erythema || 0,
      headI: pasiInput.head?.induration || 0,
      headD: pasiInput.head?.desquamation || 0,
      headArea: pasiInput.head?.areaScore || 0,
      headSubtotal: pasi.subscores?.head || 0,
      trunkE: pasiInput.trunk?.erythema || 0,
      trunkI: pasiInput.trunk?.induration || 0,
      trunkD: pasiInput.trunk?.desquamation || 0,
      trunkArea: pasiInput.trunk?.areaScore || 0,
      trunkSubtotal: pasi.subscores?.trunk || 0,
      armsE: pasiInput.arms?.erythema || 0,
      armsI: pasiInput.arms?.induration || 0,
      armsD: pasiInput.arms?.desquamation || 0,
      armsArea: pasiInput.arms?.areaScore || 0,
      armsSubtotal: pasi.subscores?.arms || 0,
      legsE: pasiInput.legs?.erythema || 0,
      legsI: pasiInput.legs?.induration || 0,
      legsD: pasiInput.legs?.desquamation || 0,
      legsArea: pasiInput.legs?.areaScore || 0,
      legsSubtotal: pasi.subscores?.legs || 0,
    };

    // ────────────────────────────────────────────────────
    //  Build NAPSI finger details for PDF
    // ────────────────────────────────────────────────────
    const fingerNames = [
      "1st (Thumb)",
      "2nd (Index)",
      "3rd (Middle)",
      "4th (Ring)",
      "5th (Little)",
    ];
    const napsiRawNails: any[] = (dto.napsi as any)?.nails || [];
    const napsiFingerDetails = fingerNames.map((name, idx) => {
      const leftF = napsiRawNails[idx];
      const rightF = napsiRawNails[idx + 5];
      const formatF = (nail: any) => {
        if (!nail || !nail.totalScore || nail.totalScore === 0) return "0";
        const mKeys = Object.entries(nail.matrix || {})
          .filter(([_, v]) => v)
          .map(([k]) => k);
        const bKeys = Object.entries(nail.bed || {})
          .filter(([_, v]) => v)
          .map(([k]) => k);
        const all = [...bKeys, ...mKeys].join(", ");
        return `${nail.totalScore} (${all})`;
      };
      return {
        fingerName: name,
        leftHandScore: formatF(leftF),
        rightHandScore: formatF(rightF),
      };
    });

    // ────────────────────────────────────────────────────
    //  Comorbidities input map for PDF
    // ────────────────────────────────────────────────────
    const comorbidityInputForPdf: Record<string, any> = {
      sex: comorbidityInput.gender || dto.patientGender || "Male",
      psaTreated:
        comorbidityInput.psoriaticArthritis?.inflammatoryPeripheralJointPain ||
        false,
      psaPeripheralPain:
        comorbidityInput.psoriaticArthritis?.inflammatoryPeripheralJointPain ||
        false,
      psaAxialPain:
        comorbidityInput.psoriaticArthritis?.inflammatoryAxialPain || false,
      psaEnthesitis: comorbidityInput.psoriaticArthritis?.enthesitis || false,
      psaDactylitis: comorbidityInput.psoriaticArthritis?.dactylitis || false,
      abdominalPerimeter: comorbidityInput.waistCircumferenceCm
        ? `${comorbidityInput.waistCircumferenceCm} cm`
        : "< 80",
      obesityTreated: false,
      sbpSelect: comorbidityInput.sbp
        ? `${comorbidityInput.sbp} mmHg`
        : "< 130",
      dbpSelect: comorbidityInput.dbp ? `${comorbidityInput.dbp} mmHg` : "< 85",
      htaTreated: comorbidityInput.isOnHypertensionTreatment || false,
      totalCholHigh: (comorbidityInput.totalCholesterol || 0) >= 200,
      hypercholTreated: comorbidityInput.isOnDyslipidemiaTreatment || false,
      ldlSelect: comorbidityInput.ldlCholesterol
        ? `${comorbidityInput.ldlCholesterol}`
        : "< 70",
      hdlSelect: comorbidityInput.hdlCholesterol
        ? `${comorbidityInput.hdlCholesterol}`
        : "> 50",
      triglyceridesSelect: comorbidityInput.triglycerides
        ? `${comorbidityInput.triglycerides}`
        : "< 150",
      hba1cSelect: comorbidityInput.hbA1c
        ? `${comorbidityInput.hbA1c}%`
        : "< 5.7%",
      fastingGlycemiaSelect: comorbidityInput.fastingGlucose
        ? `${comorbidityInput.fastingGlucose}`
        : "< 100",
      plasmaGlucoseHigh: (comorbidityInput.randomGlucose || 0) >= 200,
      diabetesSymptoms: comorbidityInput.hasDiabetesClassicSymptoms || false,
      dmTreated: comorbidityInput.isOnDiabetesTreatment || false,
      metabolicTreated: false,
      alcoholCage: comorbidityInput.cage
        ? (comorbidityInput.cage.cutDown ? 1 : 0) +
            (comorbidityInput.cage.annoyedByCriticism ? 1 : 0) +
            (comorbidityInput.cage.guiltyAboutDrinking ? 1 : 0) +
            (comorbidityInput.cage.eyeOpener ? 1 : 0) >=
          2
        : false,
      smokerType:
        comorbidityInput.tobaccoStatus === "CURRENT"
          ? "Smoker"
          : comorbidityInput.tobaccoStatus === "FORMER"
            ? "Former smoker"
            : "Non-smoking",
      mentalTreated: false,
      hadsAnxietyHigh: (comorbidityInput.hadsAnxietyScore || 0) >= 8,
      hadsDepressionSelect: comorbidityInput.hadsDepressionScore
        ? `${comorbidityInput.hadsDepressionScore}`
        : "< 8",
      suicideIdeas: false,
      cancerTreated: false,
      cancerSuspicion:
        comorbidityInput.nonMelanomaSkinCancer ||
        comorbidityInput.lymphomaSymptoms ||
        false,
      nafldTreated: false,
      liverEnzymesChanged:
        comorbidityInput.elevatedLiverEnzymes2Determinations || false,
      steatosisEcho: false,
      ibdTreated: false,
      ibdChronicDiarrhea: comorbidityInput.ibdSymptoms || false,
      ibdBloodStool: false,
      ibdRectalPain: false,
      ibdUrgency: false,
      ibdTenesmus: false,
      ibdCramps: false,
      acrSelect: "< 30",
      gfrLow: false,
      kidneyTreated: false,
    };

    // ────────────────────────────────────────────────────
    //  Generate PDF Report (if requested or by default)
    // ────────────────────────────────────────────────────
    let pdfBase64: string | undefined;
    let dbRecord: {
      assessmentId?: string;
      reportId?: string;
      patientId?: string;
    } = {};

    if (dto.generatePdf !== false) {
      try {
        const pdfBuffer = await this.pdfGenerator.generateReport({
          assessmentId: `CALC-${Date.now().toString(36).toUpperCase()}`,
          patientName: dto.patientName?.trim() || "Anonymous Patient",
          patientMobile: dto.patientMobile?.trim() || undefined,
          patientDob: undefined,
          patientGender: dto.patientGender || undefined,
          previousTreatments: dto.previousTreatments,
          doctorName: "PsoriasisCalc Online",
          createdAt: new Date(),
          bsaTotal: bsa.bsaTotal,
          bsaHead: bsa.bsaHead,
          bsaTrunk: bsa.bsaTrunk,
          bsaArms: bsa.bsaArms,
          bsaLegs: bsa.bsaLegs,
          pasiScore: pasi.pasiScore,
          pasi50: pasi.achievedPasi50,
          pasi75: pasi.achievedPasi75,
          pasi90: pasi.achievedPasi90,
          pasiDetails,
          napsiTotal: napsi.napsiTotal,
          napsiFingerDetails,
          comorbiditiesInput: comorbidityInputForPdf,
          comorbiditiesRisks: {
            flaggedSummary: comorbidityRisks.flaggedSummary,
          },
          comorbiditiesSummary: comorbidityRisks.flaggedSummary,
        });

        pdfBase64 = Buffer.from(pdfBuffer).toString("base64");
      } catch (err) {
        this.logger.error('Failed to generate PDF report', err);
      }
    }

    // ────────────────────────────────────────────────────
    //  Save calculation, patient, assessment & report to DB for admin visibility
    // ────────────────────────────────────────────────────
    if (dto.saveToDb !== false) {
      try {
        Object.assign(
          dbRecord,
          await this.saveCalculation(dto, userId, {
            bsa,
            pasi,
            pasiInput,
            napsi,
            comorbidityInput,
            comorbidityRisks,
          }),
        );
      } catch (err) {
        this.logger.error("Failed to save calculation to DB", err as any);
      }
    }

    return {
      bsa,
      pasi,
      napsi,
      comorbidityRisks,
      pdfBase64,
      sessionId: sessionId || dto.sessionId,
      ...(dto.saveToDb !== false ? dbRecord : {}),
    };
  }

  private async saveCalculation(
    dto: CalculateGuestDto,
    userId: string | undefined,
    r: { bsa: any; pasi: any; pasiInput: PasiInput; napsi: any; comorbidityInput: any; comorbidityRisks: any },
  ): Promise<{ assessmentId?: string; reportId?: string; patientId?: string }> {
    const { bsa, pasi, pasiInput, napsi, comorbidityInput, comorbidityRisks } = r;

    // A follow-up patient is only reused when it belongs to the verified caller (or caller is admin).
    let patient: Patient | null = null;
    let ownerId: string | null = null;

    if (userId) {
      const caller = await this.users.findOne({
        where: { id: userId, isActive: true },
        select: { id: true, role: true },
      });
      if (caller) {
        ownerId = caller.id;
        if (dto.patientId) {
          patient = await this.patients.findOne({
            where: caller.role === Role.ADMIN ? { id: dto.patientId } : { id: dto.patientId, userId: caller.id },
          });
          if (patient) ownerId = patient.userId;
        }
      }
    }

    if (!ownerId) {
      ownerId = await this.getFallbackOwnerId();
    }
    if (!ownerId) return {};

    const patientMobileClean = dto.patientMobile?.trim() || null;
    const patientName =
      dto.patientName?.trim() ||
      (patientMobileClean ? `Patient (${patientMobileClean})` : `Patient - ${new Date().toLocaleDateString("en-GB")}`);

    if (!patient && patientMobileClean) {
      patient = await this.patients.findOne({ where: { userId: ownerId, mobileNumber: patientMobileClean } });
    }

    const owner = ownerId;
    return this.dataSource.transaction(async (em) => {
      let cat = dto.patientCategory || "Plaque Psoriasis";
      let subcat = dto.patientSubcategory;
      if (!subcat && cat.includes(' • ')) {
        const parts = cat.split(' • ');
        cat = parts[0];
        subcat = parts.slice(1).join(' • ');
      }

      let firstTx = dto.firstTreatment;
      let secondTx = dto.secondTreatment;
      if (dto.previousTreatments && dto.previousTreatments.length > 0) {
        for (const tx of dto.previousTreatments) {
          if (!firstTx && tx.startsWith('1st: ')) firstTx = tx.replace('1st: ', '').trim();
          if (!secondTx && tx.startsWith('2nd: ')) secondTx = tx.replace('2nd: ', '').trim();
        }
      }

      if (!patient) {
        patient = await em.save(
          em.create(Patient, {
            userId: owner,
            name: truncate(patientName, 191),
            mobileNumber: patientMobileClean,
            gender:
              dto.patientGender === "Male" ? Gender.MALE : dto.patientGender === "Female" ? Gender.FEMALE : Gender.OTHER,
            category: cat,
            subcategory: subcat || undefined,
            firstTreatment: firstTx || undefined,
            secondTreatment: secondTx || undefined,
            previousTreatments: dto.previousTreatments ? dto.previousTreatments : null,
            notes: `Created from assessment calculation.`,
          }),
        );
      } else {
        const updateData: Partial<Patient> = {};
        if (dto.patientName?.trim() && (patient.name.startsWith("Guest Patient") || patient.name.startsWith("Patient"))) {
          updateData.name = dto.patientName.trim();
        }
        if (cat && (!patient.category || patient.category.trim() === '')) {
          updateData.category = cat;
        }
        if (subcat && (!patient.subcategory || patient.subcategory.trim() === '')) {
          updateData.subcategory = subcat;
        }
        if (firstTx && (!patient.firstTreatment || patient.firstTreatment.trim() === '')) {
          updateData.firstTreatment = firstTx;
        }
        if (secondTx && (!patient.secondTreatment || patient.secondTreatment.trim() === '')) {
          updateData.secondTreatment = secondTx;
        }
        if (dto.previousTreatments && dto.previousTreatments.length > 0) {
          updateData.previousTreatments = dto.previousTreatments;
        }
        if (Object.keys(updateData).length > 0) {
          await em.update(Patient, { id: patient.id }, updateData);
        }
      }

      const assessment = await em.save(
        em.create(Assessment, {
          patientId: patient.id,
          userId: owner,
          visitType: dto.visitType || "BASELINE",
          bsaHead: bsa.bsaHead,
          bsaTrunk: bsa.bsaTrunk,
          bsaArms: bsa.bsaArms,
          bsaLegs: bsa.bsaLegs,
          bsaTotal: bsa.bsaTotal,
          pasiData: { matrix: pasiInput, regionScores: pasi.subscores, ...pasi },
          pasiScore: pasi.pasiScore,
          pasi50: pasi.achievedPasi50,
          pasi75: pasi.achievedPasi75,
          pasi90: pasi.achievedPasi90,
          pgaScore: dto.pgaScore || derivePgaFromPasi(pasi.pasiScore),
          dermoscopicVascular: dto.dermoscopicVascular || deriveDermoscopicVascular(pasi.pasiScore),
          dermoscopicScale: dto.dermoscopicScale || deriveDermoscopicScale(pasi.pasiScore),
          dermoscopicBackground: dto.dermoscopicBackground || deriveDermoscopicBackground(pasi.pasiScore),
          dermoscopicAdditional: dto.dermoscopicAdditional || deriveDermoscopicAdditional(pasi.pasiScore),
          adverseEffects: dto.adverseEffects || 'None',
          dlqiScore: dto.dlqiScore !== undefined ? dto.dlqiScore : deriveDlqiFromPasi(pasi.pasiScore),
          napsiTotal: napsi.napsiTotal,
          napsiDetails: {
            fingers:
              dto.napsi?.nails?.map((n: any, i: number) => ({
                fingerIndex: i + 1,
                totalScore: n.totalScore,
                matrix: n.matrix || {},
                bed: n.bed || {},
              })) || [],
          },
          comorbiditiesInput: comorbidityInput,
          comorbiditiesRisks: comorbidityRisks,
          notes: `Calculation assessment. Patient: ${patientName}`,
        }),
      );

      const report = await em.save(
        em.create(Report, {
          assessmentId: assessment.id,
          patientId: patient.id,
          userId: owner,
          pdfUrl: null,
        }),
      );

      return { assessmentId: assessment.id, reportId: report.id, patientId: patient.id };
    });
  }

  /** Oldest doctor, else oldest admin, else oldest user (previous behaviour, now cached). */
  private getFallbackOwnerId(): Promise<string | null> {
    return this.fallbackOwner.wrap('owner', async () => {
      const [row] = await this.users.query(
        "SELECT id FROM `User` ORDER BY (role = 'DOCTOR') DESC, (role = 'ADMIN') DESC, createdAt ASC LIMIT 1",
      );
      return row?.id ?? null;
    });
  }

  private enrichSessionGeo(sessionId: string, ipAddress: string, clientGeo?: Record<string, any>) {
    lookupIpGeo(ipAddress)
      .then((geo) => {
        if (!geo) return;
        const merged = { ...geo, ...(clientGeo || {}) };
        return this.sessions.update(
          { id: sessionId },
          { geoLocation: merged, ...(geo.ip ? { ipAddress: truncate(String(geo.ip), 191) } : {}) },
        );
      })
      .catch((err) => this.logger.warn(`Geo enrichment failed: ${err?.message || err}`));
  }
}

function truncate(value: string, max: number): string {
  return value.length > max ? value.slice(0, max) : value;
}
