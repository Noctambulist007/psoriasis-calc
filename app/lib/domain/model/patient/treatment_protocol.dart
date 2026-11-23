class TreatmentProtocolItem {
  final String treatmentGroup;
  final String classModality;
  final String genericModality;
  final String commonFormStrength;

  const TreatmentProtocolItem({
    required this.treatmentGroup,
    required this.classModality,
    required this.genericModality,
    required this.commonFormStrength,
  });

  String get displayText => '$genericModality ($commonFormStrength)';
}

class TreatmentProtocol {
  static const List<String> treatmentGroups = [
    'Topical',
    'Systemic',
    'Biologic',
    'Phototherapy',
    'Other/Supportive',
  ];

  static const List<String> categories = [
    'Plaque Psoriasis',
    'Guttate Psoriasis',
    'Inverse Psoriasis',
    'Pustular Psoriasis',
    'Erythrodermic Psoriasis',
    'Nail Psoriasis',
    'Scalp Psoriasis',
    'Palmoplantar Psoriasis',
    'Psoriatic Arthritis',
    'Topical Regimen',
    'Systemic Regimen',
    'Biologic Regimen',
    'Phototherapy Regimen',
    'Other / Mixed',
  ];

  static const List<String> subcategories = [
    'Corticosteroid',
    'Vitamin D analogue',
    'Fixed combination',
    'Keratolytic',
    'Emollient/keratolytic',
    'Tar preparation',
    'Retinoid',
    'Topical immunomodulator',
    'Aryl hydrocarbon receptor agonist',
    'Conventional systemic',
    'PDE-4 inhibitor',
    'TYK2 inhibitor',
    'Systemic corticosteroids',
    'TNF inhibitor',
    'IL-12/23 inhibitor',
    'IL-17A inhibitor',
    'IL-23 inhibitor',
    'Phototherapy UVB',
    'PUVA',
    'Excimer',
    'Emollient',
    'Scalp & palmoplantar',
    'Chronic Plaque',
    'Nail involvement',
  ];

  static const List<TreatmentProtocolItem> catalog = [
    // Topical
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Clobetasol propionate', commonFormStrength: '0.05% cream/ointment/scalp application'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Betamethasone valerate', commonFormStrength: '0.1% cream/ointment'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Betamethasone dipropionate', commonFormStrength: 'Topical preparations; combination with salicylic acid'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Halobetasol propionate', commonFormStrength: '0.05% topical'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Fluocinolone acetonide', commonFormStrength: '0.025% topical'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Corticosteroid', genericModality: 'Halcinonide', commonFormStrength: '0.1% topical'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Vitamin D analogue', genericModality: 'Calcipotriol (calcipotriene)', commonFormStrength: 'Topical; fixed combination with betamethasone dipropionate'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Fixed combination', genericModality: 'Calcipotriol + betamethasone dipropionate', commonFormStrength: '0.005% + 0.05% ointment/gel/cream'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Keratolytic', genericModality: 'Salicylic acid', commonFormStrength: 'Topical preparations; combination with topical steroids'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Emollient/keratolytic', genericModality: 'Urea', commonFormStrength: '10% cream and other topical products'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Tar preparation', genericModality: 'Coal tar', commonFormStrength: 'Topical solution/shampoo/compounded preparations'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Retinoid', genericModality: 'Tazarotene', commonFormStrength: 'Topical gel/cream'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Topical immunomodulator', genericModality: 'Tacrolimus', commonFormStrength: 'Topical ointment'),
    TreatmentProtocolItem(treatmentGroup: 'Topical', classModality: 'Aryl hydrocarbon receptor agonist', genericModality: 'Tapinarof', commonFormStrength: '1% cream'),

    // Systemic
    TreatmentProtocolItem(treatmentGroup: 'Systemic', classModality: 'Conventional systemic', genericModality: 'Methotrexate', commonFormStrength: 'Oral tablets; injectable forms available'),
    TreatmentProtocolItem(treatmentGroup: 'Systemic', classModality: 'Conventional systemic', genericModality: 'Cyclosporine', commonFormStrength: 'Oral capsules/solution'),
    TreatmentProtocolItem(treatmentGroup: 'Systemic', classModality: 'Retinoid', genericModality: 'Acitretin', commonFormStrength: 'Oral capsules'),
    TreatmentProtocolItem(treatmentGroup: 'Systemic', classModality: 'PDE-4 inhibitor', genericModality: 'Apremilast', commonFormStrength: 'Oral tablets (commonly 30 mg)'),
    TreatmentProtocolItem(treatmentGroup: 'Systemic', classModality: 'TYK2 inhibitor', genericModality: 'Deucravacitinib', commonFormStrength: 'Oral tablets (commonly 6 mg)'),
    TreatmentProtocolItem(treatmentGroup: 'Systemic', classModality: 'Systemic corticosteroids', genericModality: 'Prednisolone / methylprednisolone', commonFormStrength: 'Oral systemic forms'),

    // Biologic
    TreatmentProtocolItem(treatmentGroup: 'Biologic', classModality: 'TNF inhibitor', genericModality: 'Adalimumab', commonFormStrength: 'Injection'),
    TreatmentProtocolItem(treatmentGroup: 'Biologic', classModality: 'TNF inhibitor', genericModality: 'Etanercept', commonFormStrength: 'Injection'),
    TreatmentProtocolItem(treatmentGroup: 'Biologic', classModality: 'TNF inhibitor', genericModality: 'Infliximab', commonFormStrength: 'IV infusion'),
    TreatmentProtocolItem(treatmentGroup: 'Biologic', classModality: 'IL-12/23 inhibitor', genericModality: 'Ustekinumab', commonFormStrength: 'Injection'),
    TreatmentProtocolItem(treatmentGroup: 'Biologic', classModality: 'IL-17A inhibitor', genericModality: 'Secukinumab', commonFormStrength: 'Injection'),
    TreatmentProtocolItem(treatmentGroup: 'Biologic', classModality: 'IL-17A inhibitor', genericModality: 'Ixekizumab', commonFormStrength: 'Injection'),
    TreatmentProtocolItem(treatmentGroup: 'Biologic', classModality: 'IL-23 inhibitor', genericModality: 'Guselkumab', commonFormStrength: 'Injection'),
    TreatmentProtocolItem(treatmentGroup: 'Biologic', classModality: 'IL-23 inhibitor', genericModality: 'Risankizumab', commonFormStrength: 'Injection'),

    // Phototherapy
    TreatmentProtocolItem(treatmentGroup: 'Phototherapy', classModality: 'UVB', genericModality: 'Narrowband UVB (NB-UVB)', commonFormStrength: '311–313 nm light treatment'),
    TreatmentProtocolItem(treatmentGroup: 'Phototherapy', classModality: 'PUVA', genericModality: 'Psoralen + UVA (PUVA)', commonFormStrength: 'Methoxsalen/psoralen plus UVA equipment'),
    TreatmentProtocolItem(treatmentGroup: 'Phototherapy', classModality: 'Excimer', genericModality: '308 nm excimer laser/light', commonFormStrength: 'Device-based treatment'),

    // Other/Supportive
    TreatmentProtocolItem(treatmentGroup: 'Other/Supportive', classModality: 'Emollient', genericModality: 'Light liquid paraffin + white soft paraffin + glycerin', commonFormStrength: 'Cream/lotion/ointment combinations'),
  ];

  static List<String> get quickSuggestions =>
      catalog.map((e) => '${e.genericModality} (${e.commonFormStrength})').toList();

  static List<TreatmentProtocolItem> byGroup(String group) =>
      catalog.where((e) => e.treatmentGroup == group).toList();
}
