import { ComorbidityEngineService } from './comorbidity-engine.service';

describe('ComorbidityEngineService', () => {
  let service: ComorbidityEngineService;

  beforeEach(() => {
    service = new ComorbidityEngineService();
  });

  it('should flag obesity and metabolic syndrome when criteria are met', () => {
    const result = service.evaluate({
      gender: 'MALE',
      weightKg: 105,
      heightCm: 175,
      waistCircumferenceCm: 110,
      sbp: 145,
      dbp: 92,
      fastingGlucose: 115,
      triglycerides: 210,
    });

    expect(result.obesity.probable).toBe(true);
    expect(result.hypertension.probable).toBe(true);
    expect(result.metabolicSyndrome.probable).toBe(true);
    expect(result.flaggedSummary.length).toBeGreaterThan(0);
  });
});
