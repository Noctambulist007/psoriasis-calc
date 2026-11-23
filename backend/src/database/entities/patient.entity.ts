import {
  Column,
  CreateDateColumn,
  Entity,
  Index,
  JoinColumn,
  ManyToOne,
  OneToMany,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
} from 'typeorm';
import type { User } from './user.entity';
import type { Assessment } from './assessment.entity';
import type { Report } from './report.entity';

export enum Gender {
  MALE = 'MALE',
  FEMALE = 'FEMALE',
  OTHER = 'OTHER',
}

@Entity('Patient')
@Index('Patient_userId_updatedAt_idx', ['userId', 'updatedAt'])
@Index('Patient_userId_mobileNumber_idx', ['userId', 'mobileNumber'])
@Index('Patient_mobileNumber_idx', ['mobileNumber'])
@Index('Patient_name_idx', ['name'])
export class Patient {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191 })
  userId!: string;

  @Column({ type: 'varchar', length: 191 })
  name!: string;

  @Column({ type: 'varchar', length: 191, nullable: true })
  mobileNumber!: string | null;

  @Column({ type: 'datetime', precision: 3, nullable: true })
  dateOfBirth!: Date | null;

  @Column({ type: 'enum', enum: Gender, nullable: true })
  gender!: Gender | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  photoUrl!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  notes!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  category!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  subcategory!: string | null;

  @Column({ type: 'text', nullable: true })
  firstTreatment!: string | null;

  @Column({ type: 'text', nullable: true })
  secondTreatment!: string | null;

  @Column({ type: 'json', nullable: true })
  additionalTreatments!: any;

  @Column({ type: 'json', nullable: true })
  previousTreatments!: any;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  updatedAt!: Date;

  @ManyToOne('User', (u: User) => u.patients, { createForeignKeyConstraints: false })
  @JoinColumn({ name: 'userId' })
  user?: User;

  @OneToMany('Assessment', (a: Assessment) => a.patient)
  assessments?: Assessment[];

  @OneToMany('Report', (r: Report) => r.patient)
  reports?: Report[];
}
