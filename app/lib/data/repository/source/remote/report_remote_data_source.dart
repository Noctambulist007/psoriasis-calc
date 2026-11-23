import 'package:app/domain/model/report/pdf_report_record.dart';

abstract class ReportRemoteDataSource {
  Future<List<PdfReportRecord>> getAllReports();
  Future<PdfReportRecord> generateReport({required String assessmentId, required String patientId});
  Future<List<int>> downloadReportPdf({required String id});
}
