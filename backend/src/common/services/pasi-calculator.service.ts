import { Injectable } from '@nestjs/common';

export interface PasiRegionInput {
  erythema: number; // 0-4
  induration: number; // 0-4
  desquamation: number; // 0-4
  areaScore: number; // 0-6
}

export interface PasiInput {
  head: PasiRegionInput;
  trunk: PasiRegionInput;
  arms: PasiRegionInput;
  legs: PasiRegionInput;
  baselinePasi?: number;
}

export interface PasiResult {
  pasiScore: number;
  subscores: {
    head: number;
    trunk: number;
    arms: number;
    legs: number;
  };
  pasi50Target?: number;
  pasi75Target?: number;
  pasi90Target?: number;
  achievedPasi50: boolean;
  achievedPasi75: boolean;
  achievedPasi90: boolean;
  isSevere: boolean;
  reboundWarning?: boolean;
}

@Injectable()
export class PasiCalculatorService {
  private readonly WEIGHTS = {
    head: 0.1,
    trunk: 0.3,
    arms: 0.2,
    legs: 0.4,
  };

  /**
   * Converts percentage affected in a region (0-100%) to area score (0-6).
   */
  percentageToAreaScore(percentage: number): number {
    if (percentage <= 0) return 0;
    if (percentage < 10) return 1;
    if (percentage < 30) return 2;
    if (percentage < 50) return 3;
    if (percentage < 70) return 4;
    if (percentage < 90) return 5;
    return 6;
  }

  /**
   * Calculates PASI score and subscores for all 4 body regions.
   */
  calculate(input: PasiInput): PasiResult {
    const calcRegionScore = (r: PasiRegionInput, weight: number): number => {
      const e = Math.max(0, Math.min(4, r.erythema || 0));
      const i = Math.max(0, Math.min(4, r.induration || 0));
      const d = Math.max(0, Math.min(4, r.desquamation || 0));
      const a = Math.max(0, Math.min(6, r.areaScore || 0));
      return parseFloat(((e + i + d) * a * weight).toFixed(2));
    };

    const headSubscore = calcRegionScore(input.head, this.WEIGHTS.head);
    const trunkSubscore = calcRegionScore(input.trunk, this.WEIGHTS.trunk);
    const armsSubscore = calcRegionScore(input.arms, this.WEIGHTS.arms);
    const legsSubscore = calcRegionScore(input.legs, this.WEIGHTS.legs);

    const totalPasi = parseFloat(
      (headSubscore + trunkSubscore + armsSubscore + legsSubscore).toFixed(2),
    );

    const isSevere = totalPasi > 10;
    const baseline = input.baselinePasi;

    let pasi50Target: number | undefined;
    let pasi75Target: number | undefined;
    let pasi90Target: number | undefined;
    let achievedPasi50 = false;
    let achievedPasi75 = false;
    let achievedPasi90 = false;
    let reboundWarning = false;

    if (baseline !== undefined && baseline > 0) {
      pasi50Target = parseFloat((baseline * 0.5).toFixed(2));
      pasi75Target = parseFloat((baseline * 0.25).toFixed(2));
      pasi90Target = parseFloat((baseline * 0.1).toFixed(2));

      achievedPasi50 = totalPasi <= pasi50Target;
      achievedPasi75 = totalPasi <= pasi75Target;
      achievedPasi90 = totalPasi <= pasi90Target;

      if (totalPasi >= baseline * 1.25) {
        reboundWarning = true;
      }
    }

    return {
      pasiScore: totalPasi,
      subscores: {
        head: headSubscore,
        trunk: trunkSubscore,
        arms: armsSubscore,
        legs: legsSubscore,
      },
      pasi50Target,
      pasi75Target,
      pasi90Target,
      achievedPasi50,
      achievedPasi75,
      achievedPasi90,
      isSevere,
      reboundWarning,
    };
  }
}
