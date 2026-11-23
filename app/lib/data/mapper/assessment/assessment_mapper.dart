import 'package:app/data/datasource/remote/model/response/assessment/assessment_response.dart';
import 'package:app/domain/model/assessment/assessment_record.dart';

extension AssessmentResponseMapper on AssessmentResponse {
  AssessmentRecord toAssessmentRecord() {
    return AssessmentRecord(
      id: id,
      patientId: patientId,
      userId: userId,
      patientName: patientName,
      visitType: visitType,
      visitDate: visitDate != null ? DateTime.tryParse(visitDate!) : null,
      bsaTotal: bsaTotal,
      pasiScore: pasiScore,
      pasi50: pasi50,
      pasi75: pasi75,
      pasi90: pasi90,
      pgaScore: pgaScore,
      dermoscopicVascular: dermoscopicVascular,
      dermoscopicScale: dermoscopicScale,
      dermoscopicBackground: dermoscopicBackground,
      dermoscopicAdditional: dermoscopicAdditional,
      adverseEffects: adverseEffects,
      dlqiScore: dlqiScore,
      napsiTotal: napsiTotal,
      flaggedComorbidities: flaggedComorbidities ?? [],
      notes: notes,
      createdAt: createdAt != null ? DateTime.tryParse(createdAt!) ?? DateTime.now() : DateTime.now(),
    );
  }
}
