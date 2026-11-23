import { BsaCalculatorService } from './bsa-calculator.service';

describe('BsaCalculatorService', () => {
  let service: BsaCalculatorService;

  beforeEach(() => {
    service = new BsaCalculatorService();
  });

  it('should correctly calculate total BSA and severe flag', () => {
    const result = service.calculate({
      bsaHead: 2,
      bsaTrunk: 5,
      bsaArms: 3,
      bsaLegs: 4,
    });

    expect(result.bsaTotal).toBe(14);
    expect(result.isSevere).toBe(true);
  });

  it('should classify BSA <= 10% as non-severe', () => {
    const result = service.calculate({
      bsaHead: 1,
      bsaTrunk: 2,
      bsaArms: 2,
      bsaLegs: 3,
    });

    expect(result.bsaTotal).toBe(8);
    expect(result.isSevere).toBe(false);
  });
});
