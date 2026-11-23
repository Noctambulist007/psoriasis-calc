import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Assessment, Patient, Report } from '../database/entities';
import { Role } from '../common/enums/role.enum';
import { isDuplicateEntryError } from '../common/utils/db-errors';
import { buildLongitudinalRows, LONGITUDINAL_MILESTONES } from '../common/utils/clinical-derivations';
import { PdfGeneratorService } from './services/pdf-generator.service';
import { GenerateReportDto } from './dto/generate-report.dto';

@Injectable()
export class ReportsService {
  constructor(
    @InjectRepository(Assessment) private readonly assessments: Repository<Assessment>,
    @InjectRepository(Patient) private readonly patients: Repository<Patient>,
    @InjectRepository(Report) private readonly reports: Repository<Report>,
    private pdfGenerator: PdfGeneratorService,
  ) {}

  async generateReport(userId: string, dto: GenerateReportDto, userRole?: string) {
    const qb = this.assessments
      .createQueryBuilder('a')
      .innerJoinAndSelect('a.patient', 'patient')
      .innerJoinAndSelect('a.user', 'user')
      .where('a.id = :id', { id: dto.assessmentId });
    if (userRole !== Role.ADMIN) {
      qb.andWhere('a.userId = :userId', { userId });
    }
    const assessment = await qb.getOne();

    if (!assessment || !assessment.patient || !assessment.user) {
      throw new NotFoundException(`Assessment with ID "${dto.assessmentId}" not found`);
    }

    const comorbidityRisks: any = assessment.comorbiditiesRisks || {};
    const comorbiditiesInput: any = assessment.comorbiditiesInput || {};
    const pasiData: any = assessment.pasiData || {};
    const napsiDetails: any = assessment.napsiDetails || {};

    const pdfBuffer = await this.pdfGenerator.generateReport({
      assessmentId: assessment.id,
      patientName: assessment.patient.name,
      patientMobile: assessment.patient.mobileNumber || undefined,
      patientDob: assessment.patient.dateOfBirth
        ? new Date(assessment.patient.dateOfBirth).toISOString().split('T')[0]
        : undefined,
      patientGender: assessment.patient.gender || undefined,
      previousTreatments: (assessment.patient as any).previousTreatments || undefined,
      doctorName: assessment.user.name,
      createdAt: assessment.createdAt,
      bsaTotal: assessment.bsaTotal,
      bsaHead: assessment.bsaHead,
      bsaTrunk: assessment.bsaTrunk,
      bsaArms: assessment.bsaArms,
      bsaLegs: assessment.bsaLegs,
      pasiScore: assessment.pasiScore,
      pasi50: assessment.pasi50,
      pasi75: assessment.pasi75,
      pasi90: assessment.pasi90,
      pasiDetails: pasiData.matrix ? {
        headE: pasiData.matrix.head?.erythema || 0,
        headI: pasiData.matrix.head?.induration || 0,
        headD: pasiData.matrix.head?.desquamation || 0,
        headArea: pasiData.matrix.head?.areaScore || 0,
        headSubtotal: pasiData.regionScores?.head || 0,
        trunkE: pasiData.matrix.trunk?.erythema || 0,
        trunkI: pasiData.matrix.trunk?.induration || 0,
        trunkD: pasiData.matrix.trunk?.desquamation || 0,
        trunkArea: pasiData.matrix.trunk?.areaScore || 0,
        trunkSubtotal: pasiData.regionScores?.trunk || 0,
        armsE: pasiData.matrix.arms?.erythema || 0,
        armsI: pasiData.matrix.arms?.induration || 0,
        armsD: pasiData.matrix.arms?.desquamation || 0,
        armsArea: pasiData.matrix.arms?.areaScore || 0,
        armsSubtotal: pasiData.regionScores?.arms || 0,
        legsE: pasiData.matrix.legs?.erythema || 0,
        legsI: pasiData.matrix.legs?.induration || 0,
        legsD: pasiData.matrix.legs?.desquamation || 0,
        legsArea: pasiData.matrix.legs?.areaScore || 0,
        legsSubtotal: pasiData.regionScores?.legs || 0,
      } : undefined,
      napsiTotal: assessment.napsiTotal,
      napsiFingerDetails: napsiDetails.fingers ? napsiDetails.fingers.slice(0, 5).map((f: any, idx: number) => {
        const leftF = f;
        const rightF = napsiDetails.fingers[idx + 5] || {};
        const formatF = (finger: any) => {
          if (!finger || finger.totalScore === 0) return '0';
          const m = Object.entries(finger.matrix || {}).filter(([_, v]) => v).map(([k]) => k);
          const b = Object.entries(finger.bed || {}).filter(([_, v]) => v).map(([k]) => k);
          const all = [...b, ...m].join(', ');
          return `${finger.totalScore} (${all})`;
        };
        const fingerNames = ['1st (Thumb)', '2nd (Index)', '3rd (Middle)', '4th (Ring)', '5th (Little)'];
        return {
          fingerName: fingerNames[idx] || `${idx + 1}º`,
          leftHandScore: formatF(leftF),
          rightHandScore: formatF(rightF),
        };
      }) : undefined,
      comorbiditiesInput,
      comorbiditiesRisks: comorbidityRisks,

      comorbiditiesSummary: comorbidityRisks.flaggedSummary || [],
      notes: assessment.notes || undefined,
    });


    const pdfBase64 = Buffer.from(pdfBuffer).toString('base64');

    const existingReport = await this.reports.findOne({
      where: { assessmentId: assessment.id },
      select: { id: true },
    });
    if (existingReport) {
      return { reportId: existingReport.id, assessmentId: assessment.id, pdfBase64 };
    }

    try {
      const report = await this.reports.save(
        this.reports.create({
          assessmentId: assessment.id,
          patientId: assessment.patientId,
          userId,
          pdfUrl: null,
        }),
      );
      return { reportId: report.id, assessmentId: assessment.id, pdfBase64 };
    } catch (err) {
      // Concurrent generate for the same assessment: the unique key already holds a report.
      if (!isDuplicateEntryError(err)) throw err;
      const report = await this.reports.findOneOrFail({ where: { assessmentId: assessment.id } });
      return { reportId: report.id, assessmentId: assessment.id, pdfBase64 };
    }
  }

  async findAll(userId: string, role?: string) {
    const qb = this.reports
      .createQueryBuilder('r')
      .leftJoin('r.patient', 'patient')
      .addSelect(['patient.id', 'patient.name'])
      .leftJoin('r.user', 'user')
      .addSelect(['user.id', 'user.name', 'user.email'])
      .leftJoinAndSelect('r.assessment', 'assessment')
      .orderBy('r.createdAt', 'DESC');
    if (role !== Role.ADMIN) {
      qb.where('r.userId = :userId', { userId });
    }
    return qb.getMany();
  }

  async getReportPdfBuffer(userId: string, reportId: string, userRole?: string): Promise<Uint8Array> {
    const qb = this.reports
      .createQueryBuilder('r')
      .innerJoinAndSelect('r.assessment', 'assessment')
      .innerJoinAndSelect('assessment.patient', 'patient')
      .innerJoinAndSelect('assessment.user', 'user')
      .where('r.id = :reportId', { reportId });
    if (userRole !== Role.ADMIN) {
      qb.andWhere('r.userId = :userId', { userId });
    }
    const report = await qb.getOne();

    if (!report) {
      throw new NotFoundException(`Report with ID "${reportId}" not found`);
    }

    return this.generatePdfFromReport(report);
  }

  async getPatientLongitudinalPdf(userId: string, patientId: string, userRole?: string): Promise<Uint8Array> {
    const qb = this.patients
      .createQueryBuilder('p')
      .innerJoinAndSelect('p.user', 'user')
      .where('p.id = :patientId', { patientId });
    if (userRole !== Role.ADMIN) {
      qb.andWhere('p.userId = :userId', { userId });
    }
    const patient = await qb.getOne();

    if (!patient) {
      throw new NotFoundException(`Patient with ID "${patientId}" not found`);
    }

    // The matrix only reads scalar visit fields.
    const assessments = await this.assessments.find({
      where: { patientId },
      select: {
        id: true,
        visitType: true,
        visitDate: true,
        pasiScore: true,
        bsaTotal: true,
        napsiTotal: true,
        pgaScore: true,
        dermoscopicVascular: true,
        dermoscopicScale: true,
        dermoscopicBackground: true,
        dermoscopicAdditional: true,
        adverseEffects: true,
        dlqiScore: true,
      },
      order: { visitDate: 'ASC' },
    });

    const user = patient.user!;
    return this.pdfGenerator.generateLongitudinalPdf({
      patientName: patient.name,
      patientMobile: patient.mobileNumber || undefined,
      patientDob: patient.dateOfBirth ? new Date(patient.dateOfBirth).toISOString().split('T')[0] : undefined,
      patientGender: patient.gender || undefined,
      category: patient.category || undefined,
      subcategory: patient.subcategory || undefined,
      firstTreatment: patient.firstTreatment || undefined,
      secondTreatment: patient.secondTreatment || undefined,
      additionalTreatments: patient.additionalTreatments as any,
      doctorName: user.name,
      doctorPhone: user.phone || undefined,
      doctorSpecialization: user.specialization || undefined,
      doctorHospital: user.hospital || undefined,
      doctorDegrees: user.degrees || undefined,
      doctorRegNumber: user.regNumber || undefined,
      milestones: LONGITUDINAL_MILESTONES,
      rows: buildLongitudinalRows(assessments),
    });
  }

  private generatePdfFromReport(report: any) {
    const assessment = report.assessment;
    const comorbidityRisks: any = assessment.comorbiditiesRisks || {};
    const comorbiditiesInput: any = assessment.comorbiditiesInput || {};
    const pasiData: any = assessment.pasiData || {};
    const napsiDetails: any = assessment.napsiDetails || {};

    return this.pdfGenerator.generateReport({
      assessmentId: assessment.id,
      patientName: assessment.patient.name,
      patientDob: assessment.patient.dateOfBirth
        ? new Date(assessment.patient.dateOfBirth).toISOString().split('T')[0]
        : undefined,
      patientGender: assessment.patient.gender || undefined,
      previousTreatments: (assessment.patient as any).previousTreatments || undefined,
      doctorName: assessment.user.name,
      createdAt: assessment.createdAt,
      bsaTotal: assessment.bsaTotal,
      bsaHead: assessment.bsaHead,
      bsaTrunk: assessment.bsaTrunk,
      bsaArms: assessment.bsaArms,
      bsaLegs: assessment.bsaLegs,
      pasiScore: assessment.pasiScore,
      pasi50: assessment.pasi50,
      pasi75: assessment.pasi75,
      pasi90: assessment.pasi90,
      pasiDetails: pasiData.matrix ? {
        headE: pasiData.matrix.head?.erythema || 0,
        headI: pasiData.matrix.head?.induration || 0,
        headD: pasiData.matrix.head?.desquamation || 0,
        headArea: pasiData.matrix.head?.areaScore || 0,
        headSubtotal: pasiData.regionScores?.head || 0,
        trunkE: pasiData.matrix.trunk?.erythema || 0,
        trunkI: pasiData.matrix.trunk?.induration || 0,
        trunkD: pasiData.matrix.trunk?.desquamation || 0,
        trunkArea: pasiData.matrix.trunk?.areaScore || 0,
        trunkSubtotal: pasiData.regionScores?.trunk || 0,
        armsE: pasiData.matrix.arms?.erythema || 0,
        armsI: pasiData.matrix.arms?.induration || 0,
        armsD: pasiData.matrix.arms?.desquamation || 0,
        armsArea: pasiData.matrix.arms?.areaScore || 0,
        armsSubtotal: pasiData.regionScores?.arms || 0,
        legsE: pasiData.matrix.legs?.erythema || 0,
        legsI: pasiData.matrix.legs?.induration || 0,
        legsD: pasiData.matrix.legs?.desquamation || 0,
        legsArea: pasiData.matrix.legs?.areaScore || 0,
        legsSubtotal: pasiData.regionScores?.legs || 0,
      } : undefined,
      napsiTotal: assessment.napsiTotal,
      napsiFingerDetails: napsiDetails.fingers ? napsiDetails.fingers.slice(0, 5).map((f: any, idx: number) => {
        const leftF = f;
        const rightF = napsiDetails.fingers[idx + 5] || {};
        const formatF = (finger: any) => {
          if (!finger || finger.totalScore === 0) return '0';
          const m = Object.entries(finger.matrix || {}).filter(([_, v]) => v).map(([k]) => k);
          const b = Object.entries(finger.bed || {}).filter(([_, v]) => v).map(([k]) => k);
          const all = [...b, ...m].join(', ');
          return `${finger.totalScore} (${all})`;
        };
        const fingerNames = ['1st (Thumb)', '2nd (Index)', '3rd (Middle)', '4th (Ring)', '5th (Little)'];
        return {
          fingerName: fingerNames[idx] || `${idx + 1}º`,
          leftHandScore: formatF(leftF),
          rightHandScore: formatF(rightF),
        };
      }) : undefined,
      comorbiditiesInput,
      comorbiditiesRisks: comorbidityRisks,

      comorbiditiesSummary: comorbidityRisks.flaggedSummary || [],
      notes: assessment.notes || undefined,
    });
  }

}
