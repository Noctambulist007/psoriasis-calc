import { Injectable } from '@nestjs/common';

export interface ComorbidityInput {
  gender?: 'MALE' | 'FEMALE' | 'OTHER';
  age?: number;
  weightKg?: number;
  heightCm?: number;
  waistCircumferenceCm?: number;

  // Blood Pressure
  sbp?: number;
  dbp?: number;
  isOnHypertensionTreatment?: boolean;

  // Lipid Panel
  totalCholesterol?: number; // mg/dl
  ldlCholesterol?: number; // mg/dl
  hdlCholesterol?: number; // mg/dl
  triglycerides?: number; // mg/dl
  isOnDyslipidemiaTreatment?: boolean;

  // Glucose / Glycemia
  fastingGlucose?: number; // mg/dl
  hbA1c?: number; // %
  randomGlucose?: number; // mg/dl
  hasDiabetesClassicSymptoms?: boolean;
  isOnDiabetesTreatment?: boolean;

  // Psoriatic Arthritis
  psoriaticArthritis?: {
    inflammatoryPeripheralJointPain?: boolean;
    inflammatoryAxialPain?: boolean;
    enthesitis?: boolean;
    dactylitis?: boolean;
  };

  // Alcohol (CAGE)
  drinksAlcoholDaily?: boolean;
  cage?: {
    cutDown?: boolean;
    annoyedByCriticism?: boolean;
    guiltyAboutDrinking?: boolean;
    eyeOpener?: boolean;
  };

  // Tobacco
  tobaccoStatus?: 'NEVER' | 'FORMER' | 'CURRENT';

  // HADS Anxiety / Depression
  hadsAnxietyScore?: number;
  hadsDepressionScore?: number;

  // Neoplasia
  nonMelanomaSkinCancer?: boolean;
  lymphomaSymptoms?: boolean;

  // NAFLD (Nonalcoholic Fatty Liver Disease)
  elevatedLiverEnzymes2Determinations?: boolean;

  // Inflammatory Bowel Disease
  ibdSymptoms?: boolean;
}

export interface ComorbidityRisks {
  bmi: number;
  bmiCategory: string;
  obesity: {
    probable: boolean;
    bmi: number;
    centralObesity: boolean;
  };
  psoriaticArthritis: {
    probable: boolean;
    criteriaMetCount: number;
  };
  hypertension: {
    probable: boolean;
  };
  dyslipidemia: {
    probable: boolean;
    flags: string[];
  };
  diabetes: {
    probable: boolean;
    status: 'Normal' | 'Prediabetes' | 'Diabetes';
  };
  metabolicSyndrome: {
    probable: boolean;
    criteriaMetCount: number;
  };
  alcohol: {
    cageScore: number;
    hazardousOrDependent: boolean;
    category: string;
  };
  tobacco: {
    category: string;
  };
  anxietyDepression: {
    anxietyPositive: boolean;
    depressionPositive: boolean;
  };
  neoplasia: {
    suspected: boolean;
  };
  nafld: {
    probable: boolean;
  };
  ibd: {
    suspected: boolean;
  };
  flaggedSummary: string[];
}

@Injectable()
export class ComorbidityEngineService {
  /**
   * Evaluates patient data against the Spanish Group for the Study of Psoriasis decision tree criteria.
   */
  evaluate(input: ComorbidityInput): ComorbidityRisks {
    const flaggedSummary: string[] = [];

    // 1. BMI & Obesity
    let bmi = 0;
    let bmiCategory = 'Normal';
    let isObese = false;
    let centralObesity = false;

    if (input.weightKg && input.heightCm && input.heightCm > 0) {
      const heightMeters = input.heightCm / 100;
      bmi = parseFloat((input.weightKg / (heightMeters * heightMeters)).toFixed(1));

      if (bmi < 18.5) bmiCategory = 'Underweight';
      else if (bmi <= 24.9) bmiCategory = 'Normal weight';
      else if (bmi <= 29.9) bmiCategory = 'Overweight';
      else if (bmi <= 34.9) bmiCategory = 'Obesity Type I';
      else if (bmi <= 39.9) bmiCategory = 'Obesity Type II';
      else bmiCategory = 'Morbid obesity';
    }

    if (input.waistCircumferenceCm) {
      if (input.gender === 'FEMALE' && input.waistCircumferenceCm > 88) {
        centralObesity = true;
      } else if (input.gender === 'MALE' && input.waistCircumferenceCm > 102) {
        centralObesity = true;
      } else if (input.waistCircumferenceCm > 100) {
        centralObesity = true;
      }
    }

    if (bmi >= 30 || centralObesity) {
      isObese = true;
      flaggedSummary.push(`Obesity (${bmiCategory}, Central Obesity: ${centralObesity ? 'Yes' : 'No'})`);
    }

    // 2. Psoriatic Arthritis
    let psaCount = 0;
    if (input.psoriaticArthritis) {
      if (input.psoriaticArthritis.inflammatoryPeripheralJointPain) psaCount++;
      if (input.psoriaticArthritis.inflammatoryAxialPain) psaCount++;
      if (input.psoriaticArthritis.enthesitis) psaCount++;
      if (input.psoriaticArthritis.dactylitis) psaCount++;
    }
    const psaProbable = psaCount >= 1;
    if (psaProbable) {
      flaggedSummary.push('Psoriatic Arthritis Probable (Screening Criteria Met)');
    }

    // 3. Hypertension
    const sbp = input.sbp || 0;
    const dbp = input.dbp || 0;
    const htnProbable =
      input.isOnHypertensionTreatment || (sbp >= 140 || dbp >= 90);
    if (htnProbable) {
      flaggedSummary.push(`Hypertension Probable (BP: ${sbp}/${dbp} mmHg)`);
    }

    // 4. Dyslipidemia
    const dysFlags: string[] = [];
    if (input.totalCholesterol && input.totalCholesterol >= 240) {
      dysFlags.push('High Total Cholesterol (>=240 mg/dl)');
    }
    if (input.ldlCholesterol && input.ldlCholesterol >= 130) {
      dysFlags.push('Elevated LDL-C (>=130 mg/dl)');
    }
    if (input.hdlCholesterol && input.hdlCholesterol <= 40) {
      dysFlags.push('Low HDL-C (<=40 mg/dl)');
    }
    if (input.triglycerides && input.triglycerides >= 200) {
      dysFlags.push('High Triglycerides (>=200 mg/dl)');
    }
    const dyslipidemiaProbable =
      input.isOnDyslipidemiaTreatment || dysFlags.length > 0;
    if (dyslipidemiaProbable) {
      flaggedSummary.push('Dyslipidemia Probable');
    }

    // 5. Diabetes / Glycemia
    let diabetesStatus: 'Normal' | 'Prediabetes' | 'Diabetes' = 'Normal';
    if (input.isOnDiabetesTreatment) {
      diabetesStatus = 'Diabetes';
    } else {
      const fpg = input.fastingGlucose || 0;
      const hba1c = input.hbA1c || 0;
      const randomG = input.randomGlucose || 0;

      if (
        hba1c >= 6.5 ||
        fpg >= 126 ||
        (input.hasDiabetesClassicSymptoms && randomG >= 200)
      ) {
        diabetesStatus = 'Diabetes';
      } else if (
        (fpg >= 100 && fpg <= 125) ||
        (hba1c >= 5.5 && hba1c < 6.5)
      ) {
        diabetesStatus = 'Prediabetes';
      }
    }

    if (diabetesStatus !== 'Normal') {
      flaggedSummary.push(`Glycemia Status: ${diabetesStatus}`);
    }

    // 6. Metabolic Syndrome (requires >= 3 criteria)
    let metSynCount = 0;
    // Criterion 1: Waist
    if (centralObesity) metSynCount++;
    // Criterion 2: Triglycerides > 150 or treatment
    if (
      (input.triglycerides && input.triglycerides > 150) ||
      input.isOnDyslipidemiaTreatment
    ) {
      metSynCount++;
    }
    // Criterion 3: Low HDL (<40 M / <50 F)
    if (input.hdlCholesterol) {
      if (
        (input.gender === 'FEMALE' && input.hdlCholesterol < 50) ||
        (input.gender !== 'FEMALE' && input.hdlCholesterol < 40)
      ) {
        metSynCount++;
      }
    }
    // Criterion 4: BP > 130/85 or HTN treatment
    if (sbp > 130 || dbp > 85 || input.isOnHypertensionTreatment) {
      metSynCount++;
    }
    // Criterion 5: Fasting glucose > 100 or DM treatment
    if ((input.fastingGlucose && input.fastingGlucose > 100) || input.isOnDiabetesTreatment) {
      metSynCount++;
    }

    const metSynProbable = metSynCount >= 3;
    if (metSynProbable) {
      flaggedSummary.push(`Metabolic Syndrome Probable (${metSynCount}/5 criteria met)`);
    }

    // 7. Alcohol (CAGE)
    let cageScore = 0;
    if (input.cage) {
      if (input.cage.cutDown) cageScore++;
      if (input.cage.annoyedByCriticism) cageScore++;
      if (input.cage.guiltyAboutDrinking) cageScore++;
      if (input.cage.eyeOpener) cageScore++;
    }

    let alcoholCategory = 'Social drinking';
    let alcoholHazardous = false;
    if (cageScore >= 2 || input.drinksAlcoholDaily) {
      alcoholHazardous = true;
      if (cageScore === 2) alcoholCategory = 'Hazardous drinking';
      else if (cageScore === 3) alcoholCategory = 'Harmful consumption';
      else if (cageScore >= 4) alcoholCategory = 'Alcohol dependence';
      else alcoholCategory = 'Daily alcohol consumption';
      flaggedSummary.push(`Alcohol Concern: ${alcoholCategory} (CAGE score: ${cageScore})`);
    }

    // 8. Tobacco
    const tobaccoCategory = input.tobaccoStatus || 'NEVER';
    if (tobaccoCategory === 'CURRENT') {
      flaggedSummary.push('Active Tobacco Smoking');
    }

    // 9. Anxiety & Depression (HADS)
    const anxietyScore = input.hadsAnxietyScore || 0;
    const depressionScore = input.hadsDepressionScore || 0;
    const anxietyPositive = anxietyScore >= 8 || anxietyScore >= 4; // Screening threshold
    const depressionPositive = depressionScore >= 8 || depressionScore >= 2;

    if (anxietyPositive || depressionPositive) {
      flaggedSummary.push(
        `Mood/Mental Health Concern: ${anxietyPositive ? 'Anxiety ' : ''}${depressionPositive ? 'Depression' : ''}`,
      );
    }

    // 10. Neoplasia
    const neoplasiaSuspected =
      !!input.nonMelanomaSkinCancer || !!input.lymphomaSymptoms;
    if (neoplasiaSuspected) {
      flaggedSummary.push('Neoplasia Warning (Skin Carcinoma or Lymphoma Symptoms)');
    }

    // 11. NAFLD (Nonalcoholic Fatty Liver Disease)
    const nafldProbable =
      !!input.elevatedLiverEnzymes2Determinations &&
      (isObese || metSynProbable || dyslipidemiaProbable) &&
      !alcoholHazardous;
    if (nafldProbable) {
      flaggedSummary.push('Nonalcoholic Fatty Liver Disease (NAFLD) Probable');
    }

    // 12. Inflammatory Bowel Disease
    const ibdSuspected = !!input.ibdSymptoms;
    if (ibdSuspected) {
      flaggedSummary.push('Inflammatory Bowel Disease (IBD) Symptoms Reported');
    }

    return {
      bmi,
      bmiCategory,
      obesity: {
        probable: isObese,
        bmi,
        centralObesity,
      },
      psoriaticArthritis: {
        probable: psaProbable,
        criteriaMetCount: psaCount,
      },
      hypertension: {
        probable: htnProbable,
      },
      dyslipidemia: {
        probable: dyslipidemiaProbable,
        flags: dysFlags,
      },
      diabetes: {
        probable: diabetesStatus !== 'Normal',
        status: diabetesStatus,
      },
      metabolicSyndrome: {
        probable: metSynProbable,
        criteriaMetCount: metSynCount,
      },
      alcohol: {
        cageScore,
        hazardousOrDependent: alcoholHazardous,
        category: alcoholCategory,
      },
      tobacco: {
        category: tobaccoCategory,
      },
      anxietyDepression: {
        anxietyPositive,
        depressionPositive,
      },
      neoplasia: {
        suspected: neoplasiaSuspected,
      },
      nafld: {
        probable: nafldProbable,
      },
      ibd: {
        suspected: ibdSuspected,
      },
      flaggedSummary,
    };
  }
}
