import { Injectable } from '@nestjs/common';

export interface BsaInput {
  bsaHead?: number; // Palms or % for head
  bsaTrunk?: number; // Palms or % for trunk
  bsaArms?: number; // Palms or % for arms
  bsaLegs?: number; // Palms or % for legs
}

export interface BsaResult {
  bsaHead: number;
  bsaTrunk: number;
  bsaArms: number;
  bsaLegs: number;
  bsaTotal: number;
  isSevere: boolean;
}

@Injectable()
export class BsaCalculatorService {
  /**
   * Calculates BSA based on the 4 body regions and palm rule (1 palm = 1% total BSA).
   * Total BSA > 10% is classified as severe psoriasis.
   */
  calculate(input: BsaInput): BsaResult {
    const head = Math.max(0, Math.min(10, input.bsaHead || 0));
    const trunk = Math.max(0, Math.min(30, input.bsaTrunk || 0));
    const arms = Math.max(0, Math.min(20, input.bsaArms || 0));
    const legs = Math.max(0, Math.min(40, input.bsaLegs || 0));

    const total = parseFloat((head + trunk + arms + legs).toFixed(2));
    const isSevere = total > 10;

    return {
      bsaHead: head,
      bsaTrunk: trunk,
      bsaArms: arms,
      bsaLegs: legs,
      bsaTotal: total,
      isSevere,
    };
  }
}
