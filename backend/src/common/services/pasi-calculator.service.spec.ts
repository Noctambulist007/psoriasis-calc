import { PasiCalculatorService } from './pasi-calculator.service';

describe('PasiCalculatorService', () => {
  let service: PasiCalculatorService;

  beforeEach(() => {
    service = new PasiCalculatorService();
  });

  it('should calculate max PASI score of 72.0 when all parameters are maxed out', () => {
    const maxRegion = { erythema: 4, induration: 4, desquamation: 4, areaScore: 6 };
    const result = service.calculate({
      head: maxRegion,
      trunk: maxRegion,
      arms: maxRegion,
      legs: maxRegion,
    });

    expect(result.pasiScore).toBe(72.0);
    expect(result.isSevere).toBe(true);
  });

  it('should evaluate PASI 50, 75, and 90 targets correctly against baseline', () => {
    const region = { erythema: 1, induration: 1, desquamation: 1, areaScore: 2 };
    const result = service.calculate({
      head: region,
      trunk: region,
      arms: region,
      legs: region,
      baselinePasi: 20.0,
    });

    expect(result.pasi50Target).toBe(10.0);
    expect(result.pasi75Target).toBe(5.0);
    expect(result.pasi90Target).toBe(2.0);
    expect(result.achievedPasi50).toBe(true);
  });
});
