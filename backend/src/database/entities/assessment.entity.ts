import {
  Column,
  CreateDateColumn,
  Entity,
  Index,
  JoinColumn,
  ManyToOne,
  OneToOne,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
} from 'typeorm';
import type { Patient } from './patient.entity';
import type { User } from './user.entity';
import type { Report } from './report.entity';

/** Heavy JSON columns, excluded from list/summary queries. */
export const ASSESSMENT_JSON_COLUMNS = [
  'pasiData',
  'napsiDetails',
  'comorbiditiesInput',
  'comorbiditiesRisks',
  'imageUrls',
] as const;

@Entity('Assessment')
@Index('Assessment_patientId_idx', ['patientId'])
@Index('Assessment_patientId_visitDate_idx', ['patientId', 'visitDate'])
@Index('Assessment_patientId_createdAt_idx', ['patientId', 'createdAt'])
@Index('Assessment_userId_createdAt_idx', ['userId', 'createdAt'])
@Index('Assessment_createdAt_idx', ['createdAt'])
export class Assessment {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191 })
  patientId!: string;

  @Column({ type: 'varchar', length: 191 })
  userId!: string;

  @Column({ type: 'varchar', length: 191, default: 'BASELINE' })
  visitType!: string;

  @Column({ type: 'datetime', precision: 3, default: () => 'CURRENT_TIMESTAMP(3)' })
  visitDate!: Date;

  @Column({ type: 'double', default: 0 })
  bsaHead!: number;

  @Column({ type: 'double', default: 0 })
  bsaTrunk!: number;

  @Column({ type: 'double', default: 0 })
  bsaArms!: number;

  @Column({ type: 'double', default: 0 })
  bsaLegs!: number;

  @Column({ type: 'double', default: 0 })
  bsaTotal!: number;

  @Column({ type: 'json' })
  pasiData!: any;

  @Column({ type: 'double', default: 0 })
  pasiScore!: number;

  @Column({ type: 'boolean', default: false })
  pasi50!: boolean;

  @Column({ type: 'boolean', default: false })
  pasi75!: boolean;

  @Column({ type: 'boolean', default: false })
  pasi90!: boolean;

  @Column({ type: 'varchar', length: 191, nullable: true })
  pgaScore!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  dermoscopicVascular!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  dermoscopicScale!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  dermoscopicBackground!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  dermoscopicAdditional!: string | null;

  @Column({ type: 'text', nullable: true })
  adverseEffects!: string | null;

  @Column({ type: 'int', nullable: true })
  dlqiScore!: number | null;

  @Column({ type: 'int', default: 0 })
  napsiTotal!: number;

  @Column({ type: 'json', nullable: true })
  napsiDetails!: any;

  @Column({ type: 'json', nullable: true })
  comorbiditiesInput!: any;

  @Column({ type: 'json', nullable: true })
  comorbiditiesRisks!: any;

  @Column({ type: 'json', nullable: true })
  imageUrls!: any;

  @Column({ type: 'text', nullable: true })
  notes!: string | null;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  updatedAt!: Date;

  @ManyToOne('Patient', (p: Patient) => p.assessments, { createForeignKeyConstraints: false })
  @JoinColumn({ name: 'patientId' })
  patient?: Patient;

  @ManyToOne('User', (u: User) => u.assessments, { createForeignKeyConstraints: false })
  @JoinColumn({ name: 'userId' })
  user?: User;

  @OneToOne('Report', (r: Report) => r.assessment)
  report?: Report | null;
}
