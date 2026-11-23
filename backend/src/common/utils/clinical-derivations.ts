export function derivePgaFromPasi(pasi: number): string {
  if (pasi === 0) return '0 - Clear';
  if (pasi < 3.0) return '1 - Almost Clear';
  if (pasi < 10.0) return '2 - Mild';
  if (pasi < 20.0) return '3 - Moderate';
  return '4 - Severe';
}

export function deriveDermoscopicVascular(pasi: number): string {
  if (pasi === 0) return 'None (normal vessels)';
  if (pasi < 3.0) return 'Minimal / faint vascular dots';
  if (pasi < 10.0) return 'Sparse red dots';
  return 'Regularly distributed dotted vessels';
}

export function deriveDermoscopicScale(pasi: number): string {
  if (pasi === 0) return 'None';
  if (pasi < 3.0) return 'Minimal collarette';
  if (pasi < 10.0) return 'Patchy fine scaling';
  return 'Diffuse silvery-white scale';
}

export function deriveDermoscopicBackground(pasi: number): string {
  if (pasi === 0) return 'Normal skin color';
  if (pasi < 3.0) return 'Faint pink hue';
  if (pasi < 10.0) return 'Dull pinkish-red background';
  return 'Homogeneous light red background';
}

export function deriveDermoscopicAdditional(pasi: number): string {
  if (pasi === 0) return 'None';
  if (pasi < 3.0) return 'Post-inflammatory pigmentary changes';
  if (pasi < 10.0) return 'White halos around capillary loops';
  return 'Auspitz sign positive';
}

export function deriveDlqiFromPasi(pasi: number): number {
  if (pasi === 0) return 0;
  if (pasi < 3.0) return Math.min(3, Math.max(1, Math.round(pasi * 1.0)));
  if (pasi < 10.0) return Math.min(10, Math.round(3 + (pasi - 3) * 0.8));
  if (pasi < 20.0) return Math.min(18, Math.round(10 + (pasi - 10) * 0.7));
  return Math.min(30, Math.round(18 + (pasi - 20) * 0.3));
}

export const LONGITUDINAL_MILESTONES = [
  { key: 'BASELINE', label: 'Baseline' },
  { key: 'WEEK_4', label: '4th Week' },
  { key: 'WEEK_8', label: '8th Week' },
  { key: 'WEEK_12', label: '12th Week' },
  { key: 'WEEK_16', label: '16th Week (End Point Analysis)' },
];

type Row = { parameter: string; subparameter: string | null; values: string[] };

/**
 * Builds the 16-week milestone matrix rows shared by the JSON matrix endpoint and the
 * longitudinal PDF. `assessments` must be ordered by visitDate ascending (latest visit
 * of a milestone wins).
 */
export function buildLongitudinalRows(assessments: any[]): Row[] {
  const milestoneMap: Record<string, any> = {};
  for (const a of assessments) {
    milestoneMap[a.visitType] = a;
  }

  const row = (parameter: string, subparameter: string | null, pick: (a: any) => string): Row => ({
    parameter,
    subparameter,
    values: LONGITUDINAL_MILESTONES.map((m) => {
      const a = milestoneMap[m.key];
      return a ? pick(a) : '-';
    }),
  });

  const derived = (field: string, derive: (pasi: number) => string) => (a: any) =>
    a[field] || (a.pasiScore !== undefined ? derive(a.pasiScore) : '-');

  return [
    row('PASI', null, (a) => (a.pasiScore !== undefined ? a.pasiScore.toString() : '-')),
    row('BSA (%)', null, (a) => (a.bsaTotal !== undefined ? `${a.bsaTotal}%` : '-')),
    row('NAPSI Total', null, (a) => (a.napsiTotal !== undefined ? a.napsiTotal.toString() : '-')),
    row('PGA', null, derived('pgaScore', derivePgaFromPasi)),
    row('Dermoscopic Features', 'Vascular', derived('dermoscopicVascular', deriveDermoscopicVascular)),
    row('Dermoscopic Features', 'Scale', derived('dermoscopicScale', deriveDermoscopicScale)),
    row('Dermoscopic Features', 'Color of background', derived('dermoscopicBackground', deriveDermoscopicBackground)),
    row('Dermoscopic Features', 'Additional feature', derived('dermoscopicAdditional', deriveDermoscopicAdditional)),
    row('Any adverse effects', null, (a) => a.adverseEffects || 'None'),
    row('DLQI', null, (a) => {
      if (a.dlqiScore !== null && a.dlqiScore !== undefined) return `${a.dlqiScore}/30`;
      if (a.pasiScore !== undefined) return `${deriveDlqiFromPasi(a.pasiScore)}/30`;
      return '-';
    }),
  ];
}
