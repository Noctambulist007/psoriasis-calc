import 'package:app/data/datasource/remote/api/report_api.dart';
import 'package:app/data/datasource/remote/model/response/report/report_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/mapper/report/report_mapper.dart';
import 'package:app/domain/model/report/pdf_report_record.dart';

class ReportApiImpl extends ReportApi {
  final ApiClient _client;
  static const String reportsUrl = '/reports';

  ReportApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<List<PdfReportRecord>> getAllReports() async {
    try {
      final response = await _client.get<List<dynamic>, List<PdfReportRecord>>(
        path: reportsUrl,
        converter: (jsonList) => jsonList
            .map((e) => ReportResponse.fromJson(e as Map<String, dynamic>).toPdfReportRecord())
            .toList(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<PdfReportRecord> generateReport({required String assessmentId, required String patientId}) async {
    try {
      final response = await _client.post<JSONObject, PdfReportRecord>(
        path: '$reportsUrl/generate',
        data: {'assessmentId': assessmentId, 'patientId': patientId},
        converter: (json) => ReportResponse.fromJson(json).toPdfReportRecord(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<int>> downloadReportPdf({required String id}) async {
    try {
      final response = await _client.get<List<int>, List<int>>(
        path: '$reportsUrl/$id/download',
        converter: (bytes) => bytes,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
