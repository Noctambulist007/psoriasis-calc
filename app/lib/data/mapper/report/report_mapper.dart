import 'package:app/data/datasource/remote/model/response/report/report_response.dart';
import 'package:app/domain/model/report/pdf_report_record.dart';

extension ReportResponseMapper on ReportResponse {
  PdfReportRecord toPdfReportRecord() {
    return PdfReportRecord(
      id: id,
      assessmentId: assessmentId,
      patientId: patientId,
      userId: userId,
      pdfUrl: pdfUrl,
      createdAt: createdAt != null ? DateTime.tryParse(createdAt!) ?? DateTime.now() : DateTime.now(),
    );
  }
}
