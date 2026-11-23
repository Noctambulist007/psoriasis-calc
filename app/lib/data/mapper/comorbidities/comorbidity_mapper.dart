import 'package:app/data/datasource/remote/model/response/comorbidities/comorbidity_response.dart';
import 'package:app/domain/model/calc/comorbidity_model.dart';

extension ComorbidityResponseMapper on ComorbidityResponse {
  ComorbidityItem toComorbidityItem() {
    final finalKey = code ?? key ?? id;
    final finalName = title ?? name ?? id;
    final finalCriteria = diagnosticCriteria ?? helpText;
    return ComorbidityItem(
      id: id,
      key: finalKey,
      name: finalName,
      category: category,
      description: description,
      diagnosticCriteria: finalCriteria,
      specialistReferral: specialistReferral,
    );
  }
}
