import { Column, CreateDateColumn, Entity, Index, JoinColumn, ManyToOne, OneToOne, PrimaryGeneratedColumn } from 'typeorm';
import type { Assessment } from './assessment.entity';
import type { Patient } from './patient.entity';
import type { User } from './user.entity';

@Entity('Report')
@Index('Report_userId_createdAt_idx', ['userId', 'createdAt'])
@Index('Report_patientId_idx', ['patientId'])
export class Report {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191, unique: true })
  assessmentId!: string;

  @Column({ type: 'varchar', length: 191 })
  patientId!: string;

  @Column({ type: 'varchar', length: 191 })
  userId!: string;

  @Column({ type: 'varchar', length: 191, nullable: true })
  pdfUrl!: string | null;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @OneToOne('Assessment', (a: Assessment) => a.report, { createForeignKeyConstraints: false })
  @JoinColumn({ name: 'assessmentId' })
  assessment?: Assessment;

  @ManyToOne('Patient', (p: Patient) => p.reports, { createForeignKeyConstraints: false })
  @JoinColumn({ name: 'patientId' })
  patient?: Patient;

  @ManyToOne('User', (u: User) => u.reports, { createForeignKeyConstraints: false })
  @JoinColumn({ name: 'userId' })
  user?: User;
}
