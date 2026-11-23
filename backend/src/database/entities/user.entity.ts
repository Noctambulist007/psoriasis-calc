import { Column, CreateDateColumn, Entity, OneToMany, PrimaryGeneratedColumn, UpdateDateColumn } from 'typeorm';
import { Role } from '../../common/enums/role.enum';
import type { Patient } from './patient.entity';
import type { Assessment } from './assessment.entity';
import type { Report } from './report.entity';

@Entity('User')
export class User {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191, nullable: true, unique: true })
  email!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true, unique: true })
  phone!: string | null;

  @Column({ type: 'varchar', length: 191, select: false })
  password!: string;

  @Column({ type: 'varchar', length: 191 })
  name!: string;

  @Column({ type: 'enum', enum: Role, default: Role.DOCTOR })
  role!: Role;

  @Column({ type: 'varchar', length: 191, nullable: true })
  specialization!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  hospital!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  degrees!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  regNumber!: string | null;

  @Column({ type: 'text', nullable: true })
  bio!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  consultationHours!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  avatarUrl!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  verificationCode!: string | null;

  @Column({ type: 'boolean', default: true })
  isActive!: boolean;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  updatedAt!: Date;

  @OneToMany('Patient', (p: Patient) => p.user)
  patients?: Patient[];

  @OneToMany('Assessment', (a: Assessment) => a.user)
  assessments?: Assessment[];

  @OneToMany('Report', (r: Report) => r.user)
  reports?: Report[];
}
