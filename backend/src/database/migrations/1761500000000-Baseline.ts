import { MigrationInterface, QueryRunner } from 'typeorm';

const T = 'ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci';
const ID = '`id` varchar(191) NOT NULL';
const CREATED = '`createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)';
const UPDATED = '`updatedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)';

/**
 * Baseline for the Prisma -> TypeORM switch. Fully idempotent so it is safe against the
 * existing production database:
 *  - creates any missing table (fresh installs),
 *  - gives legacy `updatedAt`/`lastActive` columns a DB default,
 *  - adds the indexes used by list/sort queries.
 */
export class Baseline1761500000000 implements MigrationInterface {
  name = 'Baseline1761500000000';

  public async up(q: QueryRunner): Promise<void> {
    const tables = [
      `CREATE TABLE IF NOT EXISTS \`User\` (
        ${ID}, \`email\` varchar(191) NULL, \`phone\` varchar(191) NULL, \`password\` varchar(191) NOT NULL,
        \`name\` varchar(191) NOT NULL, \`role\` enum('DOCTOR','ADMIN') NOT NULL DEFAULT 'DOCTOR',
        \`specialization\` varchar(191) NULL, \`hospital\` varchar(191) NULL, \`degrees\` varchar(191) NULL,
        \`regNumber\` varchar(191) NULL, \`bio\` text NULL, \`consultationHours\` varchar(191) NULL,
        \`avatarUrl\` varchar(191) NULL, \`verificationCode\` varchar(191) NULL,
        \`isActive\` tinyint(1) NOT NULL DEFAULT 1, ${CREATED}, ${UPDATED},
        PRIMARY KEY (\`id\`), UNIQUE KEY \`User_email_key\` (\`email\`), UNIQUE KEY \`User_phone_key\` (\`phone\`)
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`Patient\` (
        ${ID}, \`userId\` varchar(191) NOT NULL, \`name\` varchar(191) NOT NULL, \`mobileNumber\` varchar(191) NULL,
        \`dateOfBirth\` datetime(3) NULL, \`gender\` enum('MALE','FEMALE','OTHER') NULL, \`photoUrl\` varchar(191) NULL,
        \`notes\` varchar(191) NULL, \`category\` varchar(191) NULL, \`subcategory\` varchar(191) NULL,
        \`firstTreatment\` text NULL, \`secondTreatment\` text NULL, \`additionalTreatments\` json NULL,
        \`previousTreatments\` json NULL, ${CREATED}, ${UPDATED},
        PRIMARY KEY (\`id\`), KEY \`Patient_userId_fkey\` (\`userId\`),
        CONSTRAINT \`Patient_userId_fkey\` FOREIGN KEY (\`userId\`) REFERENCES \`User\` (\`id\`) ON DELETE RESTRICT ON UPDATE CASCADE
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`Assessment\` (
        ${ID}, \`patientId\` varchar(191) NOT NULL, \`userId\` varchar(191) NOT NULL,
        \`visitType\` varchar(191) NOT NULL DEFAULT 'BASELINE', \`visitDate\` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
        \`bsaHead\` double NOT NULL DEFAULT 0, \`bsaTrunk\` double NOT NULL DEFAULT 0, \`bsaArms\` double NOT NULL DEFAULT 0,
        \`bsaLegs\` double NOT NULL DEFAULT 0, \`bsaTotal\` double NOT NULL DEFAULT 0, \`pasiData\` json NOT NULL,
        \`pasiScore\` double NOT NULL DEFAULT 0, \`pasi50\` tinyint(1) NOT NULL DEFAULT 0, \`pasi75\` tinyint(1) NOT NULL DEFAULT 0,
        \`pasi90\` tinyint(1) NOT NULL DEFAULT 0, \`pgaScore\` varchar(191) NULL, \`dermoscopicVascular\` varchar(191) NULL,
        \`dermoscopicScale\` varchar(191) NULL, \`dermoscopicBackground\` varchar(191) NULL,
        \`dermoscopicAdditional\` varchar(191) NULL, \`adverseEffects\` text NULL, \`dlqiScore\` int NULL,
        \`napsiTotal\` int NOT NULL DEFAULT 0, \`napsiDetails\` json NULL, \`comorbiditiesInput\` json NULL,
        \`comorbiditiesRisks\` json NULL, \`imageUrls\` json NULL, \`notes\` text NULL, ${CREATED}, ${UPDATED},
        PRIMARY KEY (\`id\`), KEY \`Assessment_patientId_fkey\` (\`patientId\`), KEY \`Assessment_userId_fkey\` (\`userId\`),
        CONSTRAINT \`Assessment_patientId_fkey\` FOREIGN KEY (\`patientId\`) REFERENCES \`Patient\` (\`id\`) ON DELETE RESTRICT ON UPDATE CASCADE,
        CONSTRAINT \`Assessment_userId_fkey\` FOREIGN KEY (\`userId\`) REFERENCES \`User\` (\`id\`) ON DELETE RESTRICT ON UPDATE CASCADE
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`Report\` (
        ${ID}, \`assessmentId\` varchar(191) NOT NULL, \`patientId\` varchar(191) NOT NULL, \`userId\` varchar(191) NOT NULL,
        \`pdfUrl\` varchar(191) NULL, ${CREATED},
        PRIMARY KEY (\`id\`), UNIQUE KEY \`Report_assessmentId_key\` (\`assessmentId\`),
        KEY \`Report_patientId_fkey\` (\`patientId\`), KEY \`Report_userId_fkey\` (\`userId\`),
        CONSTRAINT \`Report_assessmentId_fkey\` FOREIGN KEY (\`assessmentId\`) REFERENCES \`Assessment\` (\`id\`) ON DELETE RESTRICT ON UPDATE CASCADE,
        CONSTRAINT \`Report_patientId_fkey\` FOREIGN KEY (\`patientId\`) REFERENCES \`Patient\` (\`id\`) ON DELETE RESTRICT ON UPDATE CASCADE,
        CONSTRAINT \`Report_userId_fkey\` FOREIGN KEY (\`userId\`) REFERENCES \`User\` (\`id\`) ON DELETE RESTRICT ON UPDATE CASCADE
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`GuestSession\` (
        ${ID}, \`ipAddress\` varchar(191) NOT NULL, \`userAgent\` varchar(191) NOT NULL, \`deviceInfo\` json NOT NULL,
        \`geoLocation\` json NULL, \`assessmentsMade\` int NOT NULL DEFAULT 0, ${CREATED},
        \`lastActive\` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
        PRIMARY KEY (\`id\`)
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`Content\` (
        ${ID}, \`slug\` varchar(191) NOT NULL, \`title\` varchar(191) NOT NULL, \`category\` varchar(191) NOT NULL,
        \`htmlContent\` text NOT NULL, \`isPublished\` tinyint(1) NOT NULL DEFAULT 1, \`order\` int NOT NULL DEFAULT 0,
        ${CREATED}, ${UPDATED}, PRIMARY KEY (\`id\`), UNIQUE KEY \`Content_slug_key\` (\`slug\`)
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`ScoreImage\` (
        ${ID}, \`title\` varchar(191) NOT NULL, \`category\` varchar(191) NOT NULL, \`score\` int NOT NULL,
        \`imageUrl\` varchar(191) NOT NULL, \`description\` text NULL, ${CREATED}, ${UPDATED}, PRIMARY KEY (\`id\`)
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`ComorbidityCriterion\` (
        ${ID}, \`category\` varchar(191) NOT NULL, \`code\` varchar(191) NOT NULL, \`title\` varchar(191) NOT NULL,
        \`description\` text NULL, \`helpText\` text NULL, \`options\` json NULL, \`type\` varchar(191) NOT NULL,
        \`riskLevel\` varchar(191) NULL, \`order\` int NOT NULL DEFAULT 0, ${CREATED}, ${UPDATED},
        PRIMARY KEY (\`id\`), UNIQUE KEY \`ComorbidityCriterion_code_key\` (\`code\`)
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`Promo\` (
        ${ID}, \`title\` varchar(191) NOT NULL, \`subtitle\` text NULL, \`imageUrl\` varchar(191) NOT NULL,
        \`linkUrl\` varchar(191) NULL, \`position\` varchar(191) NOT NULL DEFAULT 'HERO',
        \`isActive\` tinyint(1) NOT NULL DEFAULT 1, \`order\` int NOT NULL DEFAULT 0, \`startDate\` datetime(3) NULL,
        \`endDate\` datetime(3) NULL, ${CREATED}, ${UPDATED}, PRIMARY KEY (\`id\`)
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`BreakingNews\` (
        ${ID}, \`title\` varchar(191) NOT NULL, \`content\` text NULL, \`linkUrl\` varchar(191) NULL,
        \`badge\` varchar(191) NULL DEFAULT 'BREAKING', \`priority\` int NOT NULL DEFAULT 0,
        \`isActive\` tinyint(1) NOT NULL DEFAULT 1, \`startDate\` datetime(3) NULL, \`endDate\` datetime(3) NULL,
        ${CREATED}, ${UPDATED}, PRIMARY KEY (\`id\`)
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`DoctorVerificationCode\` (
        ${ID}, \`code\` varchar(191) NOT NULL, \`isUsed\` tinyint(1) NOT NULL DEFAULT 0, \`usedBy\` varchar(191) NULL,
        \`usedAt\` datetime(3) NULL, \`notes\` varchar(191) NULL, ${CREATED}, ${UPDATED},
        PRIMARY KEY (\`id\`), UNIQUE KEY \`DoctorVerificationCode_code_key\` (\`code\`)
      ) ${T}`,
      `CREATE TABLE IF NOT EXISTS \`AppVersionConfig\` (
        ${ID}, \`platform\` varchar(191) NOT NULL DEFAULT 'android', \`latestVersion\` varchar(191) NOT NULL DEFAULT '1.0.0',
        \`latestBuildNumber\` int NOT NULL DEFAULT 1, \`minRequiredVersion\` varchar(191) NOT NULL DEFAULT '1.0.0',
        \`minRequiredBuildNumber\` int NOT NULL DEFAULT 1, \`forceUpdate\` tinyint(1) NOT NULL DEFAULT 0,
        \`updateUrl\` varchar(500) NOT NULL DEFAULT 'https://play.google.com/store/apps/details?id=com.unimedunihealth.paceasy',
        \`title\` varchar(191) NOT NULL DEFAULT 'App Update Required',
        \`message\` varchar(1000) NOT NULL DEFAULT 'A newer version of PAC Easy is available on Google Play Store. Please update to continue using the application.',
        \`releaseNotes\` text NULL, ${CREATED}, ${UPDATED},
        PRIMARY KEY (\`id\`), UNIQUE KEY \`AppVersionConfig_platform_key\` (\`platform\`)
      ) ${T}`,
    ];
    for (const sql of tables) {
      await q.query(sql);
    }

    // Legacy Prisma columns have no default; give them one so raw/DEFAULT inserts never fail.
    const tsColumns: Array<[string, string]> = [
      ['User', 'updatedAt'],
      ['Patient', 'updatedAt'],
      ['Assessment', 'updatedAt'],
      ['GuestSession', 'lastActive'],
      ['Content', 'updatedAt'],
      ['ScoreImage', 'updatedAt'],
      ['ComorbidityCriterion', 'updatedAt'],
      ['Promo', 'updatedAt'],
      ['BreakingNews', 'updatedAt'],
      ['DoctorVerificationCode', 'updatedAt'],
      ['AppVersionConfig', 'updatedAt'],
    ];
    for (const [table, column] of tsColumns) {
      const rows = await q.query(
        `SELECT COLUMN_DEFAULT AS d FROM information_schema.COLUMNS
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ?`,
        [table, column],
      );
      if (rows.length && rows[0].d == null) {
        await q.query(
          `ALTER TABLE \`${table}\` MODIFY \`${column}\` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)`,
        );
      }
    }

    const indexes: Array<[string, string, string]> = [
      ['Patient', 'Patient_userId_updatedAt_idx', '`userId`, `updatedAt`'],
      ['Patient', 'Patient_userId_mobileNumber_idx', '`userId`, `mobileNumber`'],
      ['Patient', 'Patient_mobileNumber_idx', '`mobileNumber`'],
      ['Patient', 'Patient_name_idx', '`name`'],
      ['Assessment', 'Assessment_patientId_idx', '`patientId`'],
      ['Assessment', 'Assessment_patientId_createdAt_idx', '`patientId`, `createdAt`'],
      ['Assessment', 'Assessment_patientId_visitDate_idx', '`patientId`, `visitDate`'],
      ['Assessment', 'Assessment_userId_createdAt_idx', '`userId`, `createdAt`'],
      ['Assessment', 'Assessment_createdAt_idx', '`createdAt`'],
      ['Report', 'Report_patientId_idx', '`patientId`'],
      ['Report', 'Report_userId_createdAt_idx', '`userId`, `createdAt`'],
      ['GuestSession', 'GuestSession_lastActive_idx', '`lastActive`'],
      ['User', 'User_verificationCode_idx', '`verificationCode`'],
    ];
    for (const [table, name, cols] of indexes) {
      const rows = await q.query(
        `SELECT 1 FROM information_schema.STATISTICS
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND INDEX_NAME = ? LIMIT 1`,
        [table, name],
      );
      if (!rows.length) {
        await q.query(`CREATE INDEX \`${name}\` ON \`${table}\` (${cols})`);
      }
    }

    await q.query(
      `INSERT IGNORE INTO \`AppVersionConfig\` (\`id\`, \`platform\`, \`releaseNotes\`, \`createdAt\`, \`updatedAt\`)
       VALUES (UUID(), 'android', 'Critical clinical calculation enhancements and performance improvements.', NOW(3), NOW(3))`,
    );
  }

  public async down(): Promise<void> {
    // Baseline is non-destructive by design; nothing to roll back.
  }
}
