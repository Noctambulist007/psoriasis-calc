import { Column, CreateDateColumn, Entity, Index, PrimaryGeneratedColumn, UpdateDateColumn } from 'typeorm';

@Entity('GuestSession')
@Index('GuestSession_lastActive_idx', ['lastActive'])
export class GuestSession {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191 })
  ipAddress!: string;

  @Column({ type: 'varchar', length: 191 })
  userAgent!: string;

  @Column({ type: 'json' })
  deviceInfo!: any;

  @Column({ type: 'json', nullable: true })
  geoLocation!: any;

  @Column({ type: 'int', default: 0 })
  assessmentsMade!: number;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  lastActive!: Date;
}

@Entity('Content')
export class Content {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191, unique: true })
  slug!: string;

  @Column({ type: 'varchar', length: 191 })
  title!: string;

  @Column({ type: 'varchar', length: 191 })
  category!: string;

  @Column({ type: 'text' })
  htmlContent!: string;

  @Column({ type: 'boolean', default: true })
  isPublished!: boolean;

  @Column({ type: 'int', default: 0 })
  order!: number;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  updatedAt!: Date;
}

@Entity('ScoreImage')
export class ScoreImage {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191 })
  title!: string;

  @Column({ type: 'varchar', length: 191 })
  category!: string;

  @Column({ type: 'int' })
  score!: number;

  @Column({ type: 'varchar', length: 191 })
  imageUrl!: string;

  @Column({ type: 'text', nullable: true })
  description!: string | null;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  updatedAt!: Date;
}

@Entity('ComorbidityCriterion')
export class ComorbidityCriterion {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191 })
  category!: string;

  @Column({ type: 'varchar', length: 191, unique: true })
  code!: string;

  @Column({ type: 'varchar', length: 191 })
  title!: string;

  @Column({ type: 'text', nullable: true })
  description!: string | null;

  @Column({ type: 'text', nullable: true })
  helpText!: string | null;

  @Column({ type: 'json', nullable: true })
  options!: any;

  @Column({ type: 'varchar', length: 191 })
  type!: string;

  @Column({ type: 'varchar', length: 191, nullable: true })
  riskLevel!: string | null;

  @Column({ type: 'int', default: 0 })
  order!: number;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  updatedAt!: Date;
}

@Entity('Promo')
export class Promo {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191 })
  title!: string;

  @Column({ type: 'text', nullable: true })
  subtitle!: string | null;

  @Column({ type: 'varchar', length: 191 })
  imageUrl!: string;

  @Column({ type: 'varchar', length: 191, nullable: true })
  linkUrl!: string | null;

  @Column({ type: 'varchar', length: 191, default: 'HERO' })
  position!: string;

  @Column({ type: 'boolean', default: true })
  isActive!: boolean;

  @Column({ type: 'int', default: 0 })
  order!: number;

  @Column({ type: 'datetime', precision: 3, nullable: true })
  startDate!: Date | null;

  @Column({ type: 'datetime', precision: 3, nullable: true })
  endDate!: Date | null;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  updatedAt!: Date;
}

@Entity('BreakingNews')
export class BreakingNews {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191 })
  title!: string;

  @Column({ type: 'text', nullable: true })
  content!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  linkUrl!: string | null;

  @Column({ type: 'varchar', length: 191, nullable: true, default: 'BREAKING' })
  badge!: string | null;

  @Column({ type: 'int', default: 0 })
  priority!: number;

  @Column({ type: 'boolean', default: true })
  isActive!: boolean;

  @Column({ type: 'datetime', precision: 3, nullable: true })
  startDate!: Date | null;

  @Column({ type: 'datetime', precision: 3, nullable: true })
  endDate!: Date | null;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  updatedAt!: Date;
}

@Entity('DoctorVerificationCode')
export class DoctorVerificationCode {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191, unique: true })
  code!: string;

  @Column({ type: 'boolean', default: false })
  isUsed!: boolean;

  @Column({ type: 'varchar', length: 191, nullable: true })
  usedBy!: string | null;

  @Column({ type: 'datetime', precision: 3, nullable: true })
  usedAt!: Date | null;

  @Column({ type: 'varchar', length: 191, nullable: true })
  notes!: string | null;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  updatedAt!: Date;
}

@Entity('AppVersionConfig')
export class AppVersionConfig {
  @PrimaryGeneratedColumn('uuid')
  id!: string;

  @Column({ type: 'varchar', length: 191, unique: true, default: 'android' })
  platform!: string;

  @Column({ type: 'varchar', length: 191, default: '1.0.0' })
  latestVersion!: string;

  @Column({ type: 'int', default: 1 })
  latestBuildNumber!: number;

  @Column({ type: 'varchar', length: 191, default: '1.0.0' })
  minRequiredVersion!: string;

  @Column({ type: 'int', default: 1 })
  minRequiredBuildNumber!: number;

  @Column({ type: 'boolean', default: false })
  forceUpdate!: boolean;

  @Column({ type: 'varchar', length: 500 })
  updateUrl!: string;

  @Column({ type: 'varchar', length: 191, default: 'App Update Required' })
  title!: string;

  @Column({ type: 'varchar', length: 1000 })
  message!: string;

  @Column({ type: 'text', nullable: true })
  releaseNotes!: string | null;

  @CreateDateColumn({ type: 'datetime', precision: 3 })
  createdAt!: Date;

  @UpdateDateColumn({ type: 'datetime', precision: 3 })
  updatedAt!: Date;
}
