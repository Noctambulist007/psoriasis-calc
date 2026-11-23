import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Not, IsNull, Repository } from 'typeorm';
import {
  AppVersionConfig,
  Assessment,
  DoctorVerificationCode,
  GuestSession,
  Patient,
  Report,
  User,
} from '../database/entities';
import { Role } from '../common/enums/role.enum';

// [label, JSON path, expected unquoted value] evaluated in SQL, so assessment JSON
// never has to be loaded into Node to build the distribution chart.
const COMORBIDITY_FLAGS: Array<[string, string, string]> = [
  ['Psoriatic Arthritis', '$.psoriaticArthritis.probable', 'true'],
  ['Obesity', '$.obesity.probable', 'true'],
  ['Hypertension', '$.hypertension.probable', 'true'],
  ['Dyslipidemia', '$.dyslipidemia.probable', 'true'],
  ['Metabolic Syndrome', '$.metabolicSyndrome.probable', 'true'],
  ['NAFLD', '$.nafld.probable', 'true'],
  ['Alcohol Concern', '$.alcohol.hazardousOrDependent', 'true'],
  ['Active Tobacco', '$.tobacco.category', 'CURRENT'],
];

const MAX_CODES_PER_REQUEST = 1000;

@Injectable()
export class AdminService {
  constructor(
    @InjectRepository(User) private readonly users: Repository<User>,
    @InjectRepository(Patient) private readonly patients: Repository<Patient>,
    @InjectRepository(Assessment) private readonly assessments: Repository<Assessment>,
    @InjectRepository(Report) private readonly reports: Repository<Report>,
    @InjectRepository(GuestSession) private readonly sessions: Repository<GuestSession>,
    @InjectRepository(DoctorVerificationCode) private readonly codes: Repository<DoctorVerificationCode>,
    @InjectRepository(AppVersionConfig) private readonly appVersions: Repository<AppVersionConfig>,
  ) {}

  private dashboardCache: { data: any; expiresAt: number } | null = null;

  async getDashboardStats(forceFresh = false) {
    if (!forceFresh && this.dashboardCache && Date.now() < this.dashboardCache.expiresAt) {
      return this.dashboardCache.data;
    }
    const [
      totalUsers,
      totalDoctors,
      totalPatients,
      totalAssessments,
      totalReports,
      totalGuestSessions,
      totalDoctorCodes,
      codeStats,
      appVersionConfig,
      averages,
      guestCalcs,
      recentAssessments,
      usersList,
      recentGuestSessions,
      comorbidityDistribution,
    ] = await Promise.all([
      this.users.count(),
      this.users.count({ where: { role: Role.DOCTOR } }),
      this.patients.count(),
      this.assessments.count(),
      this.reports.count(),
      this.sessions.count(),
      this.codes.count(),
      this.users
        .createQueryBuilder('u')
        .select('COUNT(*)', 'withCode')
        .addSelect('COUNT(DISTINCT UPPER(TRIM(u.verificationCode)))', 'distinctCodes')
        .where("u.verificationCode IS NOT NULL AND TRIM(u.verificationCode) <> ''")
        .getRawOne(),
      this.appVersions.findOne({ where: { platform: 'android' } }),
      this.assessments
        .createQueryBuilder('a')
        .select('AVG(a.pasiScore)', 'pasiScore')
        .addSelect('AVG(a.bsaTotal)', 'bsaTotal')
        .addSelect('AVG(a.napsiTotal)', 'napsiTotal')
        .getRawOne(),
      this.sessions.createQueryBuilder('s').select('SUM(s.assessmentsMade)', 'total').getRawOne(),
      this.assessments
        .createQueryBuilder('a')
        .leftJoin('a.patient', 'patient')
        .addSelect(['patient.id', 'patient.name'])
        .leftJoin('a.user', 'user')
        .addSelect(['user.id', 'user.name', 'user.email'])
        .orderBy('a.createdAt', 'DESC')
        .take(10)
        .getMany(),
      this.getUsersList(),
      this.sessions.find({ order: { lastActive: 'DESC' }, take: 50 }),
      this.getComorbidityDistribution(),
    ]);

    const round2 = (v: unknown) => parseFloat((Number(v) || 0).toFixed(2));

    const result = {
      usersCount: totalUsers,
      doctorsCount: totalDoctors,
      patientsCount: totalPatients,
      assessmentsCount: totalAssessments,
      reportsCount: totalReports,
      guestSessionsCount: totalGuestSessions,
      guestCalculationsCount: Number(guestCalcs?.total) || 0,
      totalDoctorCodes,
      unusedDoctorCodes: totalDoctorCodes, // Codes never expire and have no limit
      usedDoctorCodes: Number(codeStats?.distinctCodes) || 0,
      totalDoctorsWithCode: Number(codeStats?.withCode) || 0,
      appVersionConfig,
      averages: {
        pasiScore: round2(averages?.pasiScore),
        bsaTotal: round2(averages?.bsaTotal),
        napsiTotal: round2(averages?.napsiTotal),
      },
      recentAssessments,
      usersList,
      recentGuestSessions,
      comorbidityDistribution,
    };

    this.dashboardCache = { data: result, expiresAt: Date.now() + 15_000 };
    return result;
  }

  async getDoctorCodes() {
    const [codes, doctors] = await Promise.all([
      this.codes.find({ order: { createdAt: 'DESC' } }),
      this.users.find({
        where: { verificationCode: Not(IsNull()) },
        select: {
          id: true,
          name: true,
          email: true,
          phone: true,
          hospital: true,
          specialization: true,
          verificationCode: true,
          createdAt: true,
        },
        order: { createdAt: 'DESC' },
      }),
    ]);

    const doctorsByCode = new Map<string, typeof doctors>();
    for (const doc of doctors) {
      if (!doc.verificationCode) continue;
      const key = doc.verificationCode.trim().toUpperCase();
      const list = doctorsByCode.get(key);
      if (list) list.push(doc);
      else doctorsByCode.set(key, [doc]);
    }

    return codes.map((c) => {
      const registeredDoctors = doctorsByCode.get(c.code.trim().toUpperCase()) || [];
      return {
        ...c,
        usageCount: registeredDoctors.length,
        registeredDoctors,
        claimedDoctor: registeredDoctors[0] ?? null,
      };
    });
  }

  async createDoctorCodes(codes: unknown, notes?: unknown) {
    if (!Array.isArray(codes)) {
      throw new BadRequestException('codes must be an array of strings');
    }
    if (codes.length > MAX_CODES_PER_REQUEST) {
      throw new BadRequestException(`At most ${MAX_CODES_PER_REQUEST} codes can be created per request`);
    }

    const unique = [
      ...new Set(
        codes
          .filter((c): c is string => typeof c === 'string')
          .map((c) => c.trim().toUpperCase())
          .filter((c) => c.length > 0 && c.length <= 191),
      ),
    ];
    if (unique.length === 0) {
      return { success: true, createdCount: 0, createdCodes: [] };
    }

    const existing = await this.codes.find({ where: { code: In(unique) }, select: { code: true } });
    const existingSet = new Set(existing.map((e) => e.code.toUpperCase()));
    const toCreate = unique.filter((c) => !existingSet.has(c));

    const note = typeof notes === 'string' && notes.trim() ? notes.trim().slice(0, 191) : 'Admin Generated Code';
    if (toCreate.length > 0) {
      await this.codes
        .createQueryBuilder()
        .insert()
        .values(toCreate.map((code) => this.codes.create({ code, notes: note, isUsed: false })))
        .orIgnore()
        .execute();
    }

    return { success: true, createdCount: toCreate.length, createdCodes: toCreate };
  }

  async getDoctorDetails(doctorId: string) {
    const doctor = await this.users.findOne({
      where: { id: doctorId },
      select: {
        id: true,
        name: true,
        email: true,
        phone: true,
        role: true,
        specialization: true,
        hospital: true,
        degrees: true,
        regNumber: true,
        avatarUrl: true,
        verificationCode: true,
        isActive: true,
        createdAt: true,
      },
    });

    if (!doctor) {
      throw new NotFoundException(`Doctor with ID ${doctorId} not found`);
    }

    const patients = await this.patients.find({ where: { userId: doctorId }, order: { createdAt: 'DESC' } });
    const patientIds = patients.map((p) => p.id);

    // Only scalar visit fields are shown in the admin timeline; JSON blobs are skipped.
    const [assessments, reportCounts] = patientIds.length
      ? await Promise.all([
          this.assessments
            .createQueryBuilder('a')
            .select([
              'a.id',
              'a.patientId',
              'a.userId',
              'a.visitType',
              'a.visitDate',
              'a.bsaTotal',
              'a.pasiScore',
              'a.pasi50',
              'a.pasi75',
              'a.pasi90',
              'a.pgaScore',
              'a.dlqiScore',
              'a.napsiTotal',
              'a.createdAt',
              'a.updatedAt',
            ])
            .leftJoin('a.report', 'report')
            .addSelect(['report.id', 'report.pdfUrl', 'report.createdAt'])
            .where('a.patientId IN (:...patientIds)', { patientIds })
            .orderBy('a.visitDate', 'DESC')
            .getMany(),
          this.reports
            .createQueryBuilder('r')
            .select('r.patientId', 'patientId')
            .addSelect('COUNT(*)', 'count')
            .where('r.patientId IN (:...patientIds)', { patientIds })
            .groupBy('r.patientId')
            .getRawMany<{ patientId: string; count: string }>(),
        ])
      : [[], []];

    const assessmentsByPatient = new Map<string, Assessment[]>();
    for (const a of assessments) {
      const list = assessmentsByPatient.get(a.patientId);
      if (list) list.push(a);
      else assessmentsByPatient.set(a.patientId, [a]);
    }
    const reportsByPatient = new Map(reportCounts.map((r) => [r.patientId, Number(r.count)]));

    let totalAssessments = 0;
    let totalReports = 0;
    let pasiSum = 0;
    let bsaSum = 0;
    let napsiSum = 0;
    let mildCount = 0;
    let moderateCount = 0;
    let severeCount = 0;
    const categoryBreakdown: Record<string, number> = {};

    for (const patient of patients) {
      const cat = patient.category || 'Plaque';
      categoryBreakdown[cat] = (categoryBreakdown[cat] || 0) + 1;

      const list = assessmentsByPatient.get(patient.id) || [];
      totalAssessments += list.length;
      totalReports += reportsByPatient.get(patient.id) || 0;

      if (list.length > 0) {
        const latest = list[0];
        if (latest.pasiScore < 10) mildCount++;
        else if (latest.pasiScore <= 15) moderateCount++;
        else severeCount++;
      }

      for (const a of list) {
        pasiSum += a.pasiScore;
        bsaSum += a.bsaTotal;
        napsiSum += a.napsiTotal;
      }
    }

    const avg = (sum: number) => (totalAssessments > 0 ? parseFloat((sum / totalAssessments).toFixed(2)) : 0);

    return {
      doctor,
      stats: {
        totalPatients: patients.length,
        totalAssessments,
        totalReports,
        avgPasi: avg(pasiSum),
        avgBsa: avg(bsaSum),
        avgNapsi: avg(napsiSum),
        severityBreakdown: { mild: mildCount, moderate: moderateCount, severe: severeCount },
        categoryBreakdown,
      },
      patients: patients.map((p) => {
        const list = assessmentsByPatient.get(p.id) || [];
        const latest = list[0] ?? null;
        return {
          id: p.id,
          name: p.name,
          mobileNumber: p.mobileNumber,
          gender: p.gender,
          dateOfBirth: p.dateOfBirth,
          notes: p.notes,
          category: p.category,
          subcategory: p.subcategory,
          firstTreatment: p.firstTreatment,
          secondTreatment: p.secondTreatment,
          createdAt: p.createdAt,
          updatedAt: p.updatedAt,
          assessmentsCount: list.length,
          reportsCount: reportsByPatient.get(p.id) || 0,
          latestAssessment: latest
            ? {
                id: latest.id,
                visitType: latest.visitType,
                visitDate: latest.visitDate,
                pasiScore: latest.pasiScore,
                bsaTotal: latest.bsaTotal,
                pgaScore: latest.pgaScore,
                dlqiScore: latest.dlqiScore,
                napsiTotal: latest.napsiTotal,
                reportId: latest.report?.id || null,
              }
            : null,
          assessments: list,
        };
      }),
    };
  }

  /** User list with per-user counts (3 grouped queries instead of a nested patient tree). */
  private async getUsersList() {
    const users = await this.users.find({
      select: {
        id: true,
        name: true,
        email: true,
        phone: true,
        role: true,
        specialization: true,
        hospital: true,
        degrees: true,
        regNumber: true,
        avatarUrl: true,
        verificationCode: true,
        isActive: true,
        createdAt: true,
      },
      order: { createdAt: 'DESC' },
    });

    const countBy = async (table: string) => {
      const rows: Array<{ userId: string; c: string }> = await this.users.query(
        `SELECT userId, COUNT(*) AS c FROM \`${table}\` GROUP BY userId`,
      );
      return new Map(rows.map((r) => [r.userId, Number(r.c)]));
    };
    const [patients, assessments, reports] = await Promise.all([
      countBy('Patient'),
      countBy('Assessment'),
      countBy('Report'),
    ]);

    return users.map((u) => ({
      ...u,
      _count: {
        patients: patients.get(u.id) || 0,
        assessments: assessments.get(u.id) || 0,
        reports: reports.get(u.id) || 0,
      },
    }));
  }

  private async getComorbidityDistribution() {
    const selects = COMORBIDITY_FLAGS.map(
      (_, i) => `COALESCE(SUM(JSON_UNQUOTE(JSON_EXTRACT(comorbiditiesRisks, ?)) = ?), 0) AS f${i}`,
    ).join(', ');
    const params = COMORBIDITY_FLAGS.flatMap(([, jsonPath, expected]) => [jsonPath, expected]);

    const [row] = await this.assessments.query(
      `SELECT ${selects} FROM \`Assessment\` WHERE comorbiditiesRisks IS NOT NULL`,
      params,
    );

    return COMORBIDITY_FLAGS.map(([name], i) => ({ name, count: Number(row?.[`f${i}`]) || 0 }));
  }
}
