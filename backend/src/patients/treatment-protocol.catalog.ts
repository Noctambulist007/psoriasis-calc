export interface TreatmentProtocolItem {
  treatmentGroup: 'Topical' | 'Systemic' | 'Biologic' | 'Phototherapy' | 'Other/Supportive';
  classModality: string;
  genericModality: string;
  commonFormStrength: string;
}

export const TREATMENT_GROUPS = [
  'Topical',
  'Systemic',
  'Biologic',
  'Phototherapy',
  'Other/Supportive',
] as const;

export const TREATMENT_PROTOCOL_CATALOG: TreatmentProtocolItem[] = [
  // Topical
  { treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Clobetasol propionate', commonFormStrength: '0.05% cream/ointment/scalp application' },
  { treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Betamethasone valerate', commonFormStrength: '0.1% cream/ointment' },
  { treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Betamethasone dipropionate', commonFormStrength: 'Topical preparations; combination with salicylic acid also listed' },
  { treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Halobetasol propionate', commonFormStrength: '0.05% topical' },
  { treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Fluocinolone acetonide', commonFormStrength: '0.025% topical' },
  { treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Halcinonide', commonFormStrength: '0.1% topical' },
  { treatmentGroup: 'Topical', classModality: 'Vitamin D analogue', genericModality: 'Calcipotriol (calcipotriene)', commonFormStrength: 'Topical; fixed combination with betamethasone dipropionate also listed' },
  { treatmentGroup: 'Topical', classModality: 'Fixed combination', genericModality: 'Calcipotriol + betamethasone dipropionate', commonFormStrength: '0.005% + 0.05% ointment/gel/cream depending on product' },
  { treatmentGroup: 'Topical', classModality: 'Keratolytic', genericModality: 'Salicylic acid', commonFormStrength: 'Topical preparations; combination with topical steroids' },
  { treatmentGroup: 'Topical', classModality: 'Emollient/keratolytic', genericModality: 'Urea', commonFormStrength: '10% cream and other topical products' },
  { treatmentGroup: 'Topical', classModality: 'Tar preparation', genericModality: 'Coal tar', commonFormStrength: 'Topical solution/shampoo/compounded preparations' },
  { treatmentGroup: 'Topical', classModality: 'Retinoid', genericModality: 'Tazarotene', commonFormStrength: 'Topical gel/cream; local availability needs confirmation' },
  { treatmentGroup: 'Topical', classModality: 'Topical immunomodulator', genericModality: 'Tacrolimus', commonFormStrength: 'Topical ointment' },
  { treatmentGroup: 'Topical', classModality: 'Aryl hydrocarbon receptor agonist', genericModality: 'Tapinarof', commonFormStrength: '1% cream' },

  // Systemic
  { treatmentGroup: 'Systemic', classModality: 'Conventional systemic', genericModality: 'Methotrexate', commonFormStrength: 'Oral tablets; injectable forms may be available' },
  { treatmentGroup: 'Systemic', classModality: 'Conventional systemic', genericModality: 'Cyclosporine', commonFormStrength: 'Oral capsules/solution' },
  { treatmentGroup: 'Systemic', classModality: 'Retinoid', genericModality: 'Acitretin', commonFormStrength: 'Oral capsules' },
  { treatmentGroup: 'Systemic', classModality: 'PDE-4 inhibitor', genericModality: 'Apremilast', commonFormStrength: 'Oral tablets (commonly 30 mg)' },
  { treatmentGroup: 'Systemic', classModality: 'TYK2 inhibitor', genericModality: 'Deucravacitinib', commonFormStrength: 'Oral tablets (commonly 6 mg)' },
  { treatmentGroup: 'Systemic', classModality: 'Systemic corticosteroids', genericModality: 'Prednisolone / methylprednisolone', commonFormStrength: 'Oral systemic forms' },

  // Biologic
  { treatmentGroup: 'Biologic', classModality: 'TNF inhibitor', genericModality: 'Adalimumab', commonFormStrength: 'Injection' },
  { treatmentGroup: 'Biologic', classModality: 'TNF inhibitor', genericModality: 'Etanercept', commonFormStrength: 'Injection' },
  { treatmentGroup: 'Biologic', classModality: 'TNF inhibitor', genericModality: 'Infliximab', commonFormStrength: 'IV infusion' },
  { treatmentGroup: 'Biologic', classModality: 'IL-12/23 inhibitor', genericModality: 'Ustekinumab', commonFormStrength: 'Injection' },
  { treatmentGroup: 'Biologic', classModality: 'IL-17A inhibitor', genericModality: 'Secukinumab', commonFormStrength: 'Injection' },
  { treatmentGroup: 'Biologic', classModality: 'IL-17A inhibitor', genericModality: 'Ixekizumab', commonFormStrength: 'Injection' },
  { treatmentGroup: 'Biologic', classModality: 'IL-23 inhibitor', genericModality: 'Guselkumab', commonFormStrength: 'Injection' },
  { treatmentGroup: 'Biologic', classModality: 'IL-23 inhibitor', genericModality: 'Risankizumab', commonFormStrength: 'Injection' },

  // Phototherapy
  { treatmentGroup: 'Phototherapy', classModality: 'UVB', genericModality: 'Narrowband UVB (NB-UVB)', commonFormStrength: '311–313 nm light treatment; not a drug generic' },
  { treatmentGroup: 'Phototherapy', classModality: 'PUVA', genericModality: 'Psoralen + UVA (PUVA)', commonFormStrength: 'Methoxsalen/psoralen plus UVA equipment' },
  { treatmentGroup: 'Phototherapy', classModality: 'Excimer', genericModality: '308 nm excimer laser/light', commonFormStrength: 'Device-based treatment; not a generic drug' },

  // Other/Supportive
  { treatmentGroup: 'Other/Supportive', classModality: 'Emollient', genericModality: 'Light liquid paraffin + white soft paraffin + glycerin', commonFormStrength: 'Cream/lotion/ointment combinations' },
];
