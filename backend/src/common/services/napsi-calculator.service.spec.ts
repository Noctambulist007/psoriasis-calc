import { NapsiCalculatorService } from './napsi-calculator.service';

describe('NapsiCalculatorService', () => {
  let service: NapsiCalculatorService;

  beforeEach(() => {
    service = new NapsiCalculatorService();
  });

  it('should correctly calculate NAPSI score based on nail matrix and bed findings', () => {
    const result = service.calculate({
      nails: [
        {
          fingerIndex: 1,
          quadrants: [
            { matrixPitting: true, bedOnycholysis: true },
            { matrixLeukonychia: true, bedSplinterHemorrhages: true },
          ],
        },
      ],
    });

    expect(result.napsiTotal).toBe(4); // 2 matrix + 2 bed signs
  });
});
