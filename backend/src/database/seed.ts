/* eslint-disable no-console */
// Usage: npm run build && npm run db:seed
//   SEED_WIPE=true            also deletes ALL patients, assessments, reports, guest sessions and doctors
//   SEED_ADMIN_PASSWORD=...   password for admin@example.com (required when the admin is first created)
import 'reflect-metadata';
import * as bcrypt from 'bcryptjs';
import * as fs from 'fs';
import * as path from 'path';
import { DataSource, Not } from 'typeorm';
import { buildDataSourceOptions } from './data-source';
import {
  Assessment,
  BreakingNews,
  ComorbidityCriterion,
  Content,
  DoctorVerificationCode,
  GuestSession,
  Patient,
  Promo,
  Report,
  ScoreImage,
  User,
} from './entities';
import { Role } from '../common/enums/role.enum';
import { loadEnvironment } from '../common/utils/env';

loadEnvironment();

const ds = new DataSource(buildDataSourceOptions());

const resFilesMapping = [
  { fileName: 'Bsa.html', slug: 'bsa', title: 'Body Surface Area (BSA) Calculator Guide', category: 'CALCULATOR_TUTORIAL', order: 1 },
  { fileName: 'Pasi.html', slug: 'pasi', title: 'PASI Score Calculation Tutorial', category: 'CALCULATOR_TUTORIAL', order: 2 },
  { fileName: 'Napsi.html', slug: 'napsi', title: 'Nail Psoriasis (NAPSI) Guide', category: 'CALCULATOR_TUTORIAL', order: 3 },
  { fileName: 'Comorbidities.html', slug: 'comorbidities', title: 'Comorbidities Decision Tree Tutorial', category: 'COMORBIDITY_GUIDE', order: 4 },
  { fileName: 'obesity.html', slug: 'obesity', title: 'Obesity & BMI Criteria', category: 'COMORBIDITY_GUIDE', order: 5 },
  { fileName: 'bp.html', slug: 'bp', title: 'Blood Pressure Measuring Protocol', category: 'COMORBIDITY_GUIDE', order: 6 },
  { fileName: 'alcohol.html', slug: 'alcohol', title: 'Alcohol CAGE Questionnaire', category: 'COMORBIDITY_GUIDE', order: 7 },
  { fileName: 'ad.html', slug: 'ad', title: 'Anxiety & Depression (HADS) Scale', category: 'COMORBIDITY_GUIDE', order: 8 },
  { fileName: 'ip.html', slug: 'ip', title: 'Psoriatic Arthritis Inflammatory Pain', category: 'COMORBIDITY_GUIDE', order: 9 },
  { fileName: 'general.html', slug: 'general', title: 'Application Features & Workflow', category: 'GENERAL', order: 10 },
  { fileName: 'about.html', slug: 'about', title: 'About & Authors Information', category: 'GENERAL', order: 11 },
];

async function main() {
  await ds.initialize();

  // 1. Optional destructive cleanup of clinical/mock data
  if (process.env.SEED_WIPE === 'true') {
    console.log('🧹 SEED_WIPE=true: deleting reports, assessments, patients, guest sessions and non-admin users...');
    await ds.transaction(async (em) => {
      await em.createQueryBuilder().delete().from(Report).execute();
      await em.createQueryBuilder().delete().from(Assessment).execute();
      await em.createQueryBuilder().delete().from(Patient).execute();
      await em.createQueryBuilder().delete().from(GuestSession).execute();
      await em.delete(User, { email: Not('admin@example.com') });
    });
    console.log('✅ Cleared Patients, Clinical Assessments, PDF Reports, Guest Sessions, and Doctor users.');
  } else {
    console.log('ℹ️  Skipping data wipe (set SEED_WIPE=true to clear clinical data).');
  }

  // 2. Ensure System Admin exists (an existing admin password is only changed when SEED_ADMIN_PASSWORD is set)
  const users = ds.getRepository(User);
  const adminPassword = process.env.SEED_ADMIN_PASSWORD;
  const admin = await users.findOne({ where: { email: 'admin@example.com' } });
  if (admin) {
    await users.update(
      { id: admin.id },
      {
        name: 'System Admin',
        role: Role.ADMIN,
        ...(adminPassword ? { password: await bcrypt.hash(adminPassword, 10) } : {}),
      },
    );
  } else {
    if (!adminPassword) {
      throw new Error('SEED_ADMIN_PASSWORD is required to create admin@example.com');
    }
    await users.save(
      users.create({
        email: 'admin@example.com',
        password: await bcrypt.hash(adminPassword, 10),
        name: 'System Admin',
        role: Role.ADMIN,
      }),
    );
  }

  console.log('✅ System Admin ready (admin@example.com).');

  // 3. Reseed Educational Guides & Reference HTML Content from backend/res/
  const possibleResDirs = [
    path.resolve(process.cwd(), 'res'),
    path.resolve(__dirname, '../res'),
    path.resolve(__dirname, '../../res'),
    path.resolve(__dirname, '../../../res'),
  ];
  const resDir = possibleResDirs.find((dir) => fs.existsSync(dir)) || possibleResDirs[0];
  console.log(`📁 Loading HTML guide files from: ${resDir}`);
  let contentSeeded = 0;

  for (const item of resFilesMapping) {
    const filePath = path.join(resDir, item.fileName);
    let htmlContent = '<h1>' + item.title + '</h1><p>Medical guide content.</p>';

    if (fs.existsSync(filePath)) {
      htmlContent = fs.readFileSync(filePath, 'utf-8');
    }

    await upsertBy(ds, Content, { slug: item.slug }, {
      slug: item.slug,
      title: item.title,
      category: item.category,
      order: item.order,
      htmlContent,
      isPublished: true,
    });
    contentSeeded++;
  }

  console.log(`✅ Seeded ${contentSeeded} Dynamic Medical Guides from backend/res.`);

  // 4. Seed Scoring Asset Images
  const scoreImagesToSeed = [
    { title: 'Erythema Grade 1 (Mild)', category: 'ERYTHEMA', score: 1, imageUrl: '/res/assets/erythema/erythema1.jpg', description: 'Mild pinkish erythema / redness' },
    { title: 'Erythema Grade 2 (Moderate)', category: 'ERYTHEMA', score: 2, imageUrl: '/res/assets/erythema/erythema2.jpg', description: 'Moderate dark pink / red erythema' },
    { title: 'Erythema Grade 3 (Severe)', category: 'ERYTHEMA', score: 3, imageUrl: '/res/assets/erythema/erythema3.jpg', description: 'Severe deep red erythema' },
    { title: 'Erythema Grade 4 (Very Severe)', category: 'ERYTHEMA', score: 4, imageUrl: '/res/assets/erythema/erythema4.jpg', description: 'Very severe intense dark red/purple erythema' },

    { title: 'Scaling Grade 1 (Mild)', category: 'SCALING', score: 1, imageUrl: '/res/assets/scaling/scaling1.jpg', description: 'Mild fine desquamation / scaling' },
    { title: 'Scaling Grade 2 (Moderate)', category: 'SCALING', score: 2, imageUrl: '/res/assets/scaling/scaling2.jpg', description: 'Moderate silvery desquamation' },
    { title: 'Scaling Grade 3 (Severe)', category: 'SCALING', score: 3, imageUrl: '/res/assets/scaling/scaling3.jpg', description: 'Severe thick desquamation' },
    { title: 'Scaling Grade 4 (Very Severe)', category: 'SCALING', score: 4, imageUrl: '/res/assets/scaling/scaling4.jpg', description: 'Very severe dense coarse desquamation' },

    { title: 'Thickness Grade 1 (Mild)', category: 'THICKNESS', score: 1, imageUrl: '/res/assets/thickness/thickness1.jpg', description: 'Mild slight elevation / induration' },
    { title: 'Thickness Grade 2 (Moderate)', category: 'THICKNESS', score: 2, imageUrl: '/res/assets/thickness/thickness2.jpg', description: 'Moderate palpable plaque elevation' },
    { title: 'Thickness Grade 3 (Severe)', category: 'THICKNESS', score: 3, imageUrl: '/res/assets/thickness/thickness3.jpg', description: 'Severe thick rounded plaque edge' },
    { title: 'Thickness Grade 4 (Very Severe)', category: 'THICKNESS', score: 4, imageUrl: '/res/assets/thickness/thickness4.jpg', description: 'Very severe marked induration' },

    { title: 'Nail Reference Grade 1', category: 'NAIL', score: 1, imageUrl: '/res/assets/nail/nail1.png', description: 'Nail evaluation reference diagram 1' },
    { title: 'Nail Reference Grade 2', category: 'NAIL', score: 2, imageUrl: '/res/assets/nail/nail2.png', description: 'Nail evaluation reference diagram 2' },
    { title: 'Nail Reference Grade 3', category: 'NAIL', score: 3, imageUrl: '/res/assets/nail/nail3.png', description: 'Nail evaluation reference diagram 3' },
    { title: 'Nail Reference Grade 4', category: 'NAIL', score: 4, imageUrl: '/res/assets/nail/nail4.png', description: 'Nail evaluation reference diagram 4' },

    { title: 'Selected Nail Reference Grade 1', category: 'SELECTED_NAIL', score: 1, imageUrl: '/res/assets/selected_nail/selected_nail1.png', description: 'Selected nail quadrant active display 1' },
    { title: 'Selected Nail Reference Grade 2', category: 'SELECTED_NAIL', score: 2, imageUrl: '/res/assets/selected_nail/selected_nail2.png', description: 'Selected nail quadrant active display 2' },
    { title: 'Selected Nail Reference Grade 3', category: 'SELECTED_NAIL', score: 3, imageUrl: '/res/assets/selected_nail/selected_nail3.png', description: 'Selected nail quadrant active display 3' },
    { title: 'Selected Nail Reference Grade 4', category: 'SELECTED_NAIL', score: 4, imageUrl: '/res/assets/selected_nail/selected_nail4.png', description: 'Selected nail quadrant active display 4' },

    { title: 'Thumb Finger Diagram', category: 'FINGER', score: 1, imageUrl: '/res/assets/finger/finger-1-thumb.jpeg', description: 'Anatomical diagram for Thumb finger (Finger 1)' },
    { title: 'Index Finger Diagram', category: 'FINGER', score: 2, imageUrl: '/res/assets/finger/finger-2-index.jpeg', description: 'Anatomical diagram for Index finger (Finger 2)' },
    { title: 'Middle Finger Diagram', category: 'FINGER', score: 3, imageUrl: '/res/assets/finger/finger-3-middle.jpeg', description: 'Anatomical diagram for Middle finger (Finger 3)' },
    { title: 'Ring Finger Diagram', category: 'FINGER', score: 4, imageUrl: '/res/assets/finger/finger-4-ring.jpeg', description: 'Anatomical diagram for Ring finger (Finger 4)' },
    { title: 'Pinky Finger Diagram', category: 'FINGER', score: 5, imageUrl: '/res/assets/finger/finger-5-pinky.jpeg', description: 'Anatomical diagram for Little / Pinky finger (Finger 5)' },
  ];

  for (const img of scoreImagesToSeed) {
    await upsertBy(ds, ScoreImage, { imageUrl: img.imageUrl }, img);
  }

  console.log(`✅ Seeded Scoring Asset Images.`);

  // 5. Seed Comorbidities Criteria
  const comorbiditiesToSeed = [
    { code: 'PSA_TREATED', category: 'ARTHRITIS', title: 'Psoriatic arthritis in treatment', type: 'TOGGLE', helpText: 'CASPAR criteria screening: inflammatory articular disease with ≥3 points.' },
    { code: 'PSA_PERIPHERAL_PAIN', category: 'ARTHRITIS', title: 'Inflammatory pain or peripheral joint swelling', type: 'TOGGLE', helpText: 'Assess for joint swelling or tenderness.' },
    { code: 'PSA_AXIAL_PAIN', category: 'ARTHRITIS', title: 'Inflammatory pain in axial skeleton', type: 'TOGGLE', helpText: 'Morning stiffness >30 min, inflammatory back pain.' },
    { code: 'PSA_ENTHESITIS', category: 'ARTHRITIS', title: 'Enthesitis (plantar fascia or Achilles tendon)', type: 'TOGGLE', helpText: 'Tenderness at tendon/ligament insertion sites.' },
    { code: 'PSA_DACTYLITIS', category: 'ARTHRITIS', title: 'Dactylitis', type: 'TOGGLE', helpText: 'Sausage-like swelling of an entire digit.' },

    { code: 'OBESITY_HEIGHT', category: 'OBESITY', title: 'Height (cm)', type: 'NUMBER', helpText: 'Measured height in centimeters.' },
    { code: 'OBESITY_WEIGHT', category: 'OBESITY', title: 'Weight (kg)', type: 'NUMBER', helpText: 'Measured weight in kilograms.' },
    { code: 'OBESITY_ABDOMINAL', category: 'OBESITY', title: 'Abdominal perimeter (cm)', type: 'SELECT', options: ['< 80', '80 ≤ x < 88', '88 ≤ x < 94', '94 ≤ x < 102', '≥ 102'], helpText: 'Waist circumference measured at iliac crest.' },
    { code: 'OBESITY_TREATED', category: 'OBESITY', title: 'Obesity in treatment', type: 'TOGGLE', helpText: 'Pharmacological or surgical treatment for obesity.' },

    { code: 'BP_SYSTOLIC', category: 'BLOOD_PRESSURE', title: 'Systolic BP (≥2 consecutive shots)', type: 'SELECT', options: ['< 130', '130 ≤ PAS < 140', 'PAS ≥ 140'], helpText: 'Systolic Blood Pressure (mmHg).' },
    { code: 'BP_DIASTOLIC', category: 'BLOOD_PRESSURE', title: 'Diastolic BP (≥2 consecutive shots)', type: 'SELECT', options: ['< 85', '85 ≤ PAD < 90', 'PAD ≥ 90'], helpText: 'Diastolic Blood Pressure (mmHg).' },
    { code: 'BP_HTA_TREATED', category: 'BLOOD_PRESSURE', title: 'HTA in treatment', type: 'TOGGLE', helpText: 'Antihypertensive therapy.' },

    { code: 'CHOL_TOTAL_HIGH', category: 'DYSLIPIDEMIA', title: 'Total cholesterol ≥ 200mg / dL', type: 'TOGGLE', helpText: 'Fasting lipid panel.' },
    { code: 'CHOL_TREATED', category: 'DYSLIPIDEMIA', title: 'Hypercholesterolemia in treatment', type: 'TOGGLE', helpText: 'Statin or lipid-lowering therapy.' },
    { code: 'LDL_LEVEL', category: 'DYSLIPIDEMIA', title: 'LDL-c (mg / dL)', type: 'SELECT', options: ['< 70', '70 ≤ LDL-c < 100', '100 ≤ LDL-c < 160', '≥ 160'], helpText: 'Low-density lipoprotein target thresholds.' },
    { code: 'HDL_LEVEL', category: 'DYSLIPIDEMIA', title: 'HDL-c (mg / dL)', type: 'SELECT', options: ['≤ 40', '40 < HDL-c ≤ 50', '> 50', 'Treated'], helpText: 'High-density lipoprotein.' },
    { code: 'TRIGLYCERIDES_LEVEL', category: 'DYSLIPIDEMIA', title: 'Triglycerides (mg / dL)', type: 'SELECT', options: ['< 150', '150 ≤ TG < 200', '200 ≤ TG < 250', '≥ 250', 'Treated'], helpText: 'Serum triglycerides level.' },
    { code: 'CVD_ISCHEMIC', category: 'DYSLIPIDEMIA', title: 'Ischemic cardiovascular disease', type: 'TOGGLE', helpText: 'Coronary artery disease, angina, myocardial infarction.' },
    { code: 'CVD_CEREBROVASCULAR', category: 'DYSLIPIDEMIA', title: 'Cerebrovascular disease', type: 'TOGGLE', helpText: 'Stroke, transient ischemic attack (TIA).' },
    { code: 'CVD_PERIPHERAL', category: 'DYSLIPIDEMIA', title: 'Peripheral arteriopathy', type: 'TOGGLE', helpText: 'Peripheral arterial disease, claudication.' },
    { code: 'CVD_KIDNEY', category: 'DYSLIPIDEMIA', title: 'Kidney disease', type: 'TOGGLE', helpText: 'Chronic kidney disease associated with CV risk.' },
    { code: 'CVD_RISK_CAT', category: 'DYSLIPIDEMIA', title: 'Cardiovascular disease risk', type: 'SELECT', options: ['Low risk', 'Several factors', 'High risk'], helpText: 'Overall AEDV cardiovascular risk classification.' },

    { code: 'GLUCOSE_HBA1C', category: 'GLYCEMIA', title: 'HbA1c', type: 'SELECT', options: ['< 5.7%', '5.7% ≤ HbA1c < 6.5%', '≥ 6.5%'], helpText: 'Glycated hemoglobin percentage.' },
    { code: 'GLUCOSE_FASTING', category: 'GLYCEMIA', title: 'Fasting glycemia (mg / dL)', type: 'SELECT', options: ['< 100', '100 ≤ G < 126 (≥2 cons)', '≥ 126'], helpText: 'Fasting plasma glucose (mg/dL).' },
    { code: 'GLUCOSE_PLASMA_HIGH', category: 'GLYCEMIA', title: 'At least 1 plasma glucose ≥ 200mg / dL', type: 'TOGGLE', helpText: 'Random plasma glucose ≥ 200 mg/dL.' },
    { code: 'GLUCOSE_SYMPTOMS', category: 'GLYCEMIA', title: 'Polyuria, polydipsia, polyphagia or weight loss', type: 'TOGGLE', helpText: 'Classic diabetic symptoms.' },
    { code: 'DM_TREATED', category: 'GLYCEMIA', title: 'Diabetes mellitus in treatment', type: 'TOGGLE', helpText: 'Insulin or oral hypoglycemic therapy.' },

    { code: 'METABOLIC_TREATED', category: 'METABOLIC_SYNDROME', title: 'Metabolic syndrome under treatment', type: 'TOGGLE', helpText: 'ATP III / NCEP criteria for metabolic syndrome.' },

    { code: 'ALCOHOL_CAGE', category: 'ALCOHOL_TOBACCO', title: 'Excessive alcohol consumption (CAGE ≥ 2)', type: 'TOGGLE', helpText: 'CAGE questionnaire.' },
    { code: 'SMOKER_TYPE', category: 'ALCOHOL_TOBACCO', title: 'Smoker type', type: 'SELECT', options: ['Non-smoking', 'Smoker', 'Former smoker'], helpText: 'Smoking status.' },

    { code: 'MENTAL_TREATED', category: 'ANXIETY_DEPRESSION', title: 'Anxiety / Depression in treatment', type: 'TOGGLE', helpText: 'Psychiatric or psychological treatment.' },
    { code: 'HADS_ANXIETY_HIGH', category: 'ANXIETY_DEPRESSION', title: 'HADS-A ≥ 8', type: 'TOGGLE', helpText: 'Hospital Anxiety and Depression Scale.' },
    { code: 'HADS_DEPRESSION_SCALE', category: 'ANXIETY_DEPRESSION', title: 'Scale HADS-D', type: 'SELECT', options: ['< 8', '8 ≤ HADS-D < 15', '≥ 15'], helpText: 'Hospital Anxiety and Depression Scale.' },
    { code: 'SUICIDE_IDEAS', category: 'ANXIETY_DEPRESSION', title: 'Suicide Ideas', type: 'TOGGLE', helpText: 'Emergency evaluation required if positive.' },

    { code: 'CANCER_TREATED', category: 'NEOPLASIA', title: 'Neoplasia in treatment', type: 'TOGGLE', helpText: 'Active oncological treatment.' },
    { code: 'CANCER_SUSPICION', category: 'NEOPLASIA', title: 'Clinical suspicion', type: 'TOGGLE', helpText: 'B-symptoms and painless lymphadenopathy.' },

    { code: 'NAFLD_TREATED', category: 'FATTY_LIVER', title: 'Fatty liver N-A in treatment', type: 'TOGGLE', helpText: 'Non-alcoholic fatty liver disease (NAFLD/MASLD).' },
    { code: 'ENZYMES_CHANGED', category: 'FATTY_LIVER', title: 'Change in liver enzymes: ALT, AST, GGT', type: 'TOGGLE', helpText: 'Elevated transaminases or GGT.' },
    { code: 'STEATOSIS_ECHO', category: 'FATTY_LIVER', title: 'Abdominal echo shows steatosis', type: 'TOGGLE', helpText: 'Ultrasound evidence of hepatic steatosis.' },

    { code: 'IBD_TREATED', category: 'IBD', title: 'Inflammatory bowel disease in treatment', type: 'TOGGLE', helpText: 'Crohn disease or Ulcerative colitis.' },
    { code: 'IBD_CHRONIC_DIARRHEA', category: 'IBD', title: 'Chronic diarrhea (+4 weeks)', type: 'TOGGLE', helpText: 'Diarrhea lasting over 4 weeks.' },
    { code: 'IBD_BLOOD_STOOL', category: 'IBD', title: 'Blood in stool', type: 'TOGGLE', helpText: 'Hematochezia or melena.' },
    { code: 'IBD_RECTAL_PAIN', category: 'IBD', title: 'Rectal pain or bleeding', type: 'TOGGLE', helpText: 'Proctitis symptoms.' },
    { code: 'IBD_URGENCY', category: 'IBD', title: 'Intestinal urgency', type: 'TOGGLE', helpText: 'Fecal urgency.' },
    { code: 'IBD_TENESMUS', category: 'IBD', title: 'Rectal tenesmus', type: 'TOGGLE', helpText: 'Feeling of incomplete evacuation.' },
    { code: 'IBD_CRAMPS', category: 'IBD', title: 'Cramps or chronic abdominal pain', type: 'TOGGLE', helpText: 'Recurrent abdominal pain.' },

    { code: 'ACR_LEVEL', category: 'KIDNEY', title: 'ACR (mg / g)', type: 'SELECT', options: ['< 30', '30 ≤ ACR < 300', '≥ 300'], helpText: 'Albumin-to-Creatinine Ratio.' },
    { code: 'GFR_LOW', category: 'KIDNEY', title: 'GFR < 60 ml/min/1.73m²', type: 'TOGGLE', helpText: 'Glomerular Filtration Rate.' },
    { code: 'KIDNEY_TREATED', category: 'KIDNEY', title: 'Kidney disease in treatment', type: 'TOGGLE', helpText: 'Chronic kidney disease therapy.' },
  ];

  for (const c of comorbiditiesToSeed) {
    await upsertBy(ds, ComorbidityCriterion, { code: c.code }, c);
  }

  console.log(`✅ Seeded Comorbidity Criteria.`);

  // 6. Seed Promotional Banners
  const promosToSeed = [
    {
      title: 'Psoriasis Clinical Awareness Campaign 2026',
      subtitle: 'Explore the latest AEDV guidelines for PASI score & comorbidity risk management.',
      imageUrl: '/res/assets/uploads/promo_hero_banner.jpg',
      linkUrl: 'https://psoriasiscalc.kernostudio.com/guides',
      position: 'HERO',
      isActive: true,
      order: 1,
    },
    {
      title: 'Nail Psoriasis Assessment Guide (NAPSI)',
      subtitle: 'Learn quadrant assessment methods for 10 finger nail scoring.',
      imageUrl: '/res/assets/uploads/promo_napsi_guide.jpg',
      linkUrl: 'https://psoriasiscalc.kernostudio.com/guides/napsi',
      position: 'SIDEBAR',
      isActive: true,
      order: 2,
    },
    {
      title: 'New Comorbidity Decision Tree Features',
      subtitle: 'Instant screening for Psoriatic Arthritis, Obesity, and Metabolic Syndrome.',
      imageUrl: '/res/assets/uploads/promo_comorbidities.jpg',
      linkUrl: 'https://psoriasiscalc.kernostudio.com/calculator',
      position: 'POPUP',
      isActive: true,
      order: 3,
    },
  ];

  for (const promo of promosToSeed) {
    await upsertBy(ds, Promo, { title: promo.title }, promo);
  }

  console.log('✅ Seeded Promotional Banners.');

  // 7. Seed Breaking News Items
  const breakingNewsToSeed = [
    {
      title: 'AEDV Spanish Protocol 2026 Updated with PASI & BSA Scoring Directives',
      content: 'The Spanish Academy of Dermatology and Venereology (AEDV) releases 2026 standardized guidelines for moderate-to-severe psoriasis evaluation.',
      linkUrl: 'https://psoriasiscalc.kernostudio.com/guides/general',
      badge: 'BREAKING',
      priority: 10,
      isActive: true,
    },
    {
      title: 'New Biologic Target Guidelines for PASI 90 & PASI 100 Remission',
      content: 'Updated clinical endpoints highlight PASI 90 as the primary therapeutic milestone in systemic psoriasis therapy.',
      linkUrl: 'https://psoriasiscalc.kernostudio.com/guides/pasi',
      badge: 'UPDATE',
      priority: 5,
      isActive: true,
    },
  ];

  for (const news of breakingNewsToSeed) {
    await upsertBy(ds, BreakingNews, { title: news.title }, news);
  }

  console.log('✅ Seeded Breaking News Items.');

  // 8. Seed Doctor Verification Codes
  const verificationCodesToSeed = [
    { code: 'DOC-7788', notes: 'Standard Doctor Test Code 1' },
    { code: 'DOC-9901', notes: 'Standard Doctor Test Code 2' },
    { code: 'MED-4412', notes: 'Medical Officer Verification Code' },
    { code: 'UNIMED-101', notes: 'Unimed Partner Doctor Code' },
    { code: 'PAC-EASY-01', notes: 'PAC Easy Launch Test Code 1' },
    { code: 'PAC-EASY-02', notes: 'PAC Easy Launch Test Code 2' },
    { code: 'PAC-EASY-03', notes: 'PAC Easy Launch Test Code 3' },
  ];

  const codes = ds.getRepository(DoctorVerificationCode);
  for (const item of verificationCodesToSeed) {
    if (!(await codes.exists({ where: { code: item.code } }))) {
      await codes.save(codes.create({ code: item.code, isUsed: false, notes: item.notes }));
    }
  }

  console.log('✅ Seeded Doctor Verification Codes for Testing.');

  console.log('\n🎉 Seed complete! System Admin, Educational Guides & Doctor Codes are active.');
}

async function upsertBy<T extends { id: string }>(
  dataSource: DataSource,
  entity: new () => T,
  where: Partial<T>,
  data: Partial<T>,
) {
  const repo = dataSource.getRepository(entity);
  const existing = await repo.findOne({ where: where as any, select: { id: true } as any });
  if (existing) {
    await repo.update({ id: existing.id } as any, data as any);
  } else {
    await repo.save(repo.create(data as any));
  }
}

main()
  .catch((e) => {
    console.error('❌ Seeding error:', e);
    process.exitCode = 1;
  })
  .finally(async () => {
    if (ds.isInitialized) await ds.destroy();
  });
