import 'package:flutter_test/flutter_test.dart';
import 'package:app/domain/model/calc/bsa_model.dart';
import 'package:app/domain/model/calc/pasi_model.dart';

void main() {
  group('Psoriasis Scoring Logic Unit Tests', () {
    test('BSA total calculation should sum head, trunk, arms, and legs', () {
      const bsa = BsaInput(head: 2.0, trunk: 5.0, arms: 3.0, legs: 4.0);
      expect(bsa.totalBsa, equals(14.0));
      expect(bsa.totalBsa >= 10, isTrue); // Severe disease classification
    });

    test('PASI region score sumSigns should sum erythema, induration, and desquamation', () {
      const region = PasiRegionScore(erythema: 2, induration: 2, desquamation: 2, areaScore: 3);
      expect(region.sumSigns, equals(6));
    });
  });
}
