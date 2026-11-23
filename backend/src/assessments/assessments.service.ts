import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Assessment, Patient } from '../database/entities';
import { Role } from '../common/enums/role.enum';
import { BsaCalculatorService } from '../common/services/bsa-calculator.service';
import { PasiCalculatorService } from '../common/services/pasi-calculator.service';
import { NapsiCalculatorService } from '../common/services/napsi-calculator.service';
import { ComorbidityEngineService } from '../common/services/comorbidity-engine.service';
import { CreateAssessmentDto } from './dto/create-assessment.dto';

@Injectable()
export class AssessmentsService {
  constructor(
    @InjectRepository(Assessment) private readonly assessments: Repository<Assessment>,
    @InjectRepository(Patient) private readonly patients: Repository<Patient>,
    private bsaCalculator: BsaCalculatorService,
    private pasiCalculator: PasiCalculatorService,
    private napsiCalculator: NapsiCalculatorService,
    private comorbidityEngine: ComorbidityEngineService,
  ) {}

  async create(userId: string, dto: CreateAssessmentDto, userRole?: string) {
    // 1. Ensure patient exists and belongs to the caller
    const patient = await this.patients.findOne({
      where: userRole === Role.ADMIN ? { id: dto.patientId } : { id: dto.patientId, userId },
      select: { id: true, gender: true },
    });

    if (!patient) {
      throw new NotFoundException(`Patient with ID "${dto.patientId}" not found`);
    }

    // 2. BSA Calculation
    const bsaResult = this.bsaCalculator.calculate(dto.bsa || {});

    // 3. PASI Calculation
    const defaultRegion = { erythema: 0, induration: 0, desquamation: 0, areaScore: 0 };
    const pasiInput = dto.pasi || {
      head: defaultRegion,
      trunk: defaultRegion,
      arms: defaultRegion,
      legs: defaultRegion,
    };
    if (dto.baselinePasi) {
      pasiInput.baselinePasi = dto.baselinePasi;
    }
    const pasiResult = this.pasiCalculator.calculate(pasiInput);
    const finalPasiScore = dto.customPasiScore !== undefined ? dto.customPasiScore : pasiResult.pasiScore;

    // 4. NAPSI Calculation
    const napsiResult = this.napsiCalculator.calculate(dto.napsi || { nails: [] });

    // 5. Comorbidity Evaluation
    const comorbidityInput = dto.comorbidities || {};
    if (!comorbidityInput.gender && patient.gender) {
      comorbidityInput.gender = patient.gender;
    }
    const comorbidityRisks = this.comorbidityEngine.evaluate(comorbidityInput);

    // 6. Save Assessment Record
    const saved = await this.assessments.save(
      this.assessments.create({
        patientId: dto.patientId,
        userId,
        visitType: dto.visitType || 'BASELINE',
        visitDate: dto.visitDate ? new Date(dto.visitDate) : new Date(),

        bsaHead: bsaResult.bsaHead,
        bsaTrunk: bsaResult.bsaTrunk,
        bsaArms: bsaResult.bsaArms,
        bsaLegs: bsaResult.bsaLegs,
        bsaTotal: bsaResult.bsaTotal,

        pasiData: pasiResult,
        pasiScore: finalPasiScore,
        pasi50: pasiResult.achievedPasi50,
        pasi75: pasiResult.achievedPasi75,
        pasi90: pasiResult.achievedPasi90,

        pgaScore: dto.pgaScore ?? null,
        dermoscopicVascular: dto.dermoscopicVascular ?? null,
        dermoscopicScale: dto.dermoscopicScale ?? null,
        dermoscopicBackground: dto.dermoscopicBackground ?? null,
        dermoscopicAdditional: dto.dermoscopicAdditional ?? null,
        adverseEffects: dto.adverseEffects ?? null,
        dlqiScore: dto.dlqiScore ?? null,

        napsiTotal: napsiResult.napsiTotal,
        napsiDetails: napsiResult.nailScores,

        comorbiditiesInput: comorbidityInput,
        comorbiditiesRisks: comorbidityRisks,

        imageUrls: dto.imageUrls || [],
        notes: dto.notes ?? null,
      }),
    );

    return this.assessments.findOneOrFail({ where: { id: saved.id }, relations: { patient: true } });
  }

  async findAll(userId: string, patientId?: string, userRole?: string) {
    const where: any = userRole === Role.ADMIN ? {} : { userId };
    if (patientId) {
      where.patientId = patientId;
    }

    return this.assessments
      .createQueryBuilder('a')
      .leftJoinAndSelect('a.patient', 'patient')
      .leftJoin('a.user', 'user')
      .addSelect(['user.id', 'user.name', 'user.email'])
      .leftJoinAndSelect('a.report', 'report')
      .where(where)
      .orderBy('a.createdAt', 'DESC')
      .getMany();
  }

  async findOne(userId: string, id: string, userRole?: string) {
    const qb = this.assessments
      .createQueryBuilder('a')
      .leftJoinAndSelect('a.patient', 'patient')
      .leftJoin('a.user', 'user')
      .addSelect(['user.id', 'user.name', 'user.email'])
      .leftJoinAndSelect('a.report', 'report')
      .where('a.id = :id', { id });
    if (userRole !== Role.ADMIN) {
      qb.andWhere('a.userId = :userId', { userId });
    }

    const assessment = await qb.getOne();
    if (!assessment) {
      throw new NotFoundException(`Assessment with ID "${id}" not found`);
    }

    return assessment;
  }

  async remove(userId: string, id: string, userRole?: string) {
    const assessment = await this.findOne(userId, id, userRole);
    await this.assessments.manager.transaction(async (em) => {
      await em.delete('Report', { assessmentId: id });
      await em.delete(Assessment, { id });
    });
    return assessment;
  }
}
