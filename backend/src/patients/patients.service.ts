import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectDataSource, InjectRepository } from '@nestjs/typeorm';
import { Brackets, DataSource, In, Repository, SelectQueryBuilder } from 'typeorm';
import { Assessment, ASSESSMENT_JSON_COLUMNS, Patient, Report } from '../database/entities';
import { Role } from '../common/enums/role.enum';
import { buildLongitudinalRows, LONGITUDINAL_MILESTONES } from '../common/utils/clinical-derivations';
import { CreatePatientDto } from './dto/create-patient.dto';
import { UpdatePatientDto } from './dto/update-patient.dto';
import { TREATMENT_GROUPS, TREATMENT_PROTOCOL_CATALOG } from './treatment-protocol.catalog';

const USER_SUMMARY = ['id', 'name', 'phone', 'email', 'specialization', 'hospital'];
const USER_DETAIL = [...USER_SUMMARY, 'degrees', 'regNumber'];

@Injectable()
export class PatientsService {
  constructor(
    @InjectDataSource() private readonly dataSource: DataSource,
    @InjectRepository(Patient) private readonly patients: Repository<Patient>,
    @InjectRepository(Assessment) private readonly assessments: Repository<Assessment>,
  ) {}

  getTreatmentProtocol() {
    return {
      groups: TREATMENT_GROUPS,
      catalog: TREATMENT_PROTOCOL_CATALOG,
    };
  }

  async create(userId: string, dto: CreatePatientDto, userRole?: string) {
    // Only admins may file a patient under another doctor.
    const ownerId = userRole === Role.ADMIN && dto.doctorId ? dto.doctorId : userId;
    const saved = await this.patients.save(
      this.patients.create({
        userId: ownerId,
        name: dto.name.trim(),
        mobileNumber: dto.mobileNumber?.trim() || null,
        dateOfBirth: dto.dateOfBirth ? new Date(dto.dateOfBirth) : null,
        gender: dto.gender ?? null,
        photoUrl: dto.photoUrl ?? null,
        notes: dto.notes ?? null,
        category: dto.category ?? null,
        subcategory: dto.subcategory ?? null,
        firstTreatment: dto.firstTreatment ?? null,
        secondTreatment: dto.secondTreatment ?? null,
        additionalTreatments: dto.additionalTreatments ?? null,
        previousTreatments: dto.previousTreatments ?? null,
      }),
    );
    return this.withUser(saved.id, USER_DETAIL);
  }

  async findAll(userId: string, search?: string, userRole?: string, filterDoctorId?: string) {
    const qb = this.withUserJoin(this.patients.createQueryBuilder('p'), USER_SUMMARY).orderBy('p.updatedAt', 'DESC');

    if (userRole !== Role.ADMIN) {
      qb.where('p.userId = :userId', { userId });
    } else if (filterDoctorId) {
      qb.where('p.userId = :userId', { userId: filterDoctorId });
    }

    if (search) {
      const term = `%${search.replace(/[\\%_]/g, (c) => `\\${c}`)}%`;
      qb.andWhere(
        new Brackets((w) =>
          w.where('p.name LIKE :term', { term })
            .orWhere('p.mobileNumber LIKE :term', { term })
            .orWhere('p.category LIKE :term', { term }),
        ),
      );
    }

    const patients = await qb.getMany();
    if (patients.length === 0) return [];

    // Lists only need visit summaries; the per-visit JSON blobs are skipped here.
    const byPatient = await this.loadAssessments(
      patients.map((p) => p.id),
      false,
    );

    return patients.map((p) => {
      const list = byPatient.get(p.id) || [];
      return { ...p, assessments: list, _count: { assessments: list.length } };
    });
  }

  async findOne(userId: string, patientId: string, userRole?: string) {
    const qb = this.withUserJoin(this.patients.createQueryBuilder('p'), USER_DETAIL).where('p.id = :patientId', {
      patientId,
    });
    if (userRole !== Role.ADMIN) {
      qb.andWhere('p.userId = :userId', { userId });
    }

    const patient = await qb.getOne();
    if (!patient) {
      throw new NotFoundException(`Patient with ID "${patientId}" not found`);
    }

    const byPatient = await this.loadAssessments([patient.id], true);
    return { ...patient, assessments: byPatient.get(patient.id) || [] };
  }

  async update(userId: string, patientId: string, dto: UpdatePatientDto, userRole?: string) {
    await this.assertAccess(userId, patientId, userRole);

    const patch: Partial<Patient> = {
      ...(dto.name !== undefined && { name: dto.name.trim() }),
      ...(dto.mobileNumber !== undefined && { mobileNumber: dto.mobileNumber?.trim() || null }),
      ...(dto.dateOfBirth !== undefined && { dateOfBirth: dto.dateOfBirth ? new Date(dto.dateOfBirth) : null }),
      ...(dto.gender !== undefined && { gender: dto.gender }),
      ...(dto.photoUrl !== undefined && { photoUrl: dto.photoUrl }),
      ...(dto.notes !== undefined && { notes: dto.notes }),
      ...(dto.category !== undefined && { category: dto.category }),
      ...(dto.subcategory !== undefined && { subcategory: dto.subcategory }),
      ...(dto.firstTreatment !== undefined && { firstTreatment: dto.firstTreatment }),
      ...(dto.secondTreatment !== undefined && { secondTreatment: dto.secondTreatment }),
      ...(dto.additionalTreatments !== undefined && { additionalTreatments: dto.additionalTreatments }),
      ...(dto.previousTreatments !== undefined && { previousTreatments: dto.previousTreatments }),
    };
    if (Object.keys(patch).length > 0) {
      await this.patients.update({ id: patientId }, patch);
    }

    return this.withUser(patientId, USER_SUMMARY);
  }

  async remove(userId: string, patientId: string, userRole?: string) {
    const patient = await this.assertAccess(userId, patientId, userRole);

    // FKs are ON DELETE RESTRICT, so dependants are removed first, atomically.
    await this.dataSource.transaction(async (em) => {
      await em.delete(Report, { patientId });
      await em.delete(Assessment, { patientId });
      await em.delete(Patient, { id: patientId });
    });

    return patient;
  }

  async getLongitudinalMatrix(userId: string, patientId: string, userRole?: string) {
    const patient = await this.findOne(userId, patientId, userRole);
    const assessments = patient.assessments || [];

    return {
      patient: {
        id: patient.id,
        name: patient.name,
        mobileNumber: patient.mobileNumber,
        gender: patient.gender,
        dateOfBirth: patient.dateOfBirth,
        category: patient.category,
        subcategory: patient.subcategory,
        firstTreatment: patient.firstTreatment,
        secondTreatment: patient.secondTreatment,
        additionalTreatments: patient.additionalTreatments,
        doctor: patient.user,
      },
      milestones: LONGITUDINAL_MILESTONES,
      rows: buildLongitudinalRows(assessments),
      assessments,
    };
  }

  async getAssessments(userId: string, patientId: string, userRole?: string) {
    await this.assertAccess(userId, patientId, userRole);

    const where: any = { patientId };
    if (userRole !== Role.ADMIN) {
      where.userId = userId;
    }

    return this.assessments.find({
      where,
      order: { createdAt: 'DESC' },
      relations: { report: true },
    });
  }

  private async assertAccess(userId: string, patientId: string, userRole?: string) {
    const patient = await this.patients.findOne({
      where: userRole === Role.ADMIN ? { id: patientId } : { id: patientId, userId },
    });
    if (!patient) {
      throw new NotFoundException(`Patient with ID "${patientId}" not found`);
    }
    return patient;
  }

  private withUserJoin(qb: SelectQueryBuilder<Patient>, userFields: string[]) {
    return qb.leftJoin('p.user', 'user').addSelect(userFields.map((f) => `user.${f}`));
  }

  private withUser(patientId: string, userFields: string[]) {
    return this.withUserJoin(this.patients.createQueryBuilder('p'), userFields)
      .where('p.id = :patientId', { patientId })
      .getOneOrFail();
  }

  /** Loads assessments (+ report) for many patients in one query, ordered by visitDate asc. */
  private async loadAssessments(patientIds: string[], includeJson: boolean) {
    const columns = this.assessments.metadata.columns
      .map((c) => c.propertyName)
      .filter((name) => includeJson || !(ASSESSMENT_JSON_COLUMNS as readonly string[]).includes(name));

    const rows = await this.assessments.find({
      where: { patientId: In(patientIds) },
      select: Object.fromEntries(columns.map((c) => [c, true])) as any,
      relations: { report: true },
      order: { visitDate: 'ASC' },
    });

    const grouped = new Map<string, Assessment[]>();
    for (const a of rows) {
      const list = grouped.get(a.patientId);
      if (list) list.push(a);
      else grouped.set(a.patientId, [a]);
    }
    return grouped;
  }
}
