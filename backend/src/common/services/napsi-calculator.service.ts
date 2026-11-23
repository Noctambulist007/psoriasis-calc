import { Injectable } from '@nestjs/common';

export interface NailQuadrantEvaluation {
  matrixPitting?: boolean;
  matrixLeukonychia?: boolean;
  matrixCrumbling?: boolean;
  matrixRedSpotsLunula?: boolean;

  bedOnycholysis?: boolean;
  bedSalmonPatch?: boolean;
  bedSubungualHyperkeratosis?: boolean;
  bedSplinterHemorrhages?: boolean;
}

export interface NailEvaluation {
  fingerIndex: number; // 1-10 (1-5 right hand, 6-10 left hand)
  quadrants: NailQuadrantEvaluation[]; // Array of up to 4 quadrants
}

export interface NapsiInput {
  nails: NailEvaluation[];
}

export interface NapsiResult {
  napsiTotal: number; // 0-80
  nailScores: {
    fingerIndex: number;
    matrixScore: number; // 0-4
    bedScore: number; // 0-4
    totalScore: number; // 0-8
  }[];
}

@Injectable()
export class NapsiCalculatorService {
  /**
   * Calculates the NAPSI (Nail Psoriasis Severity Index) score (0 - 80).
   */
  calculate(input: NapsiInput): NapsiResult {
    let napsiTotal = 0;
    const nailScores: NapsiResult['nailScores'] = [];

    if (!input.nails || !Array.isArray(input.nails)) {
      return { napsiTotal: 0, nailScores: [] };
    }

    for (const nail of input.nails) {
      let matrixHasPitting = false;
      let matrixHasLeukonychia = false;
      let matrixHasCrumbling = false;
      let matrixHasRedSpots = false;

      let bedHasOnycholysis = false;
      let bedHasSalmonPatch = false;
      let bedHasHyperkeratosis = false;
      let bedHasSplinter = false;

      // Check across quadrants
      if (nail.quadrants && Array.isArray(nail.quadrants)) {
        for (const q of nail.quadrants) {
          if (q.matrixPitting) matrixHasPitting = true;
          if (q.matrixLeukonychia) matrixHasLeukonychia = true;
          if (q.matrixCrumbling) matrixHasCrumbling = true;
          if (q.matrixRedSpotsLunula) matrixHasRedSpots = true;

          if (q.bedOnycholysis) bedHasOnycholysis = true;
          if (q.bedSalmonPatch) bedHasSalmonPatch = true;
          if (q.bedSubungualHyperkeratosis) bedHasHyperkeratosis = true;
          if (q.bedSplinterHemorrhages) bedHasSplinter = true;
        }
      }

      // Matrix score: 1 point for each matrix parameter present in at least 1 quadrant (0-4)
      const matrixScore =
        (matrixHasPitting ? 1 : 0) +
        (matrixHasLeukonychia ? 1 : 0) +
        (matrixHasCrumbling ? 1 : 0) +
        (matrixHasRedSpots ? 1 : 0);

      // Bed score: 1 point for each bed parameter present in at least 1 quadrant (0-4)
      const bedScore =
        (bedHasOnycholysis ? 1 : 0) +
        (bedHasSalmonPatch ? 1 : 0) +
        (bedHasHyperkeratosis ? 1 : 0) +
        (bedHasSplinter ? 1 : 0);

      const totalScore = matrixScore + bedScore;
      napsiTotal += totalScore;

      nailScores.push({
        fingerIndex: nail.fingerIndex,
        matrixScore,
        bedScore,
        totalScore,
      });
    }

    return {
      napsiTotal: Math.min(80, napsiTotal),
      nailScores,
    };
  }
}
