import 'package:app/data/datasource/remote/api/patient_api.dart';
import 'package:app/data/datasource/remote/model/request/patient/create_patient_request.dart';
import 'package:app/data/datasource/remote/model/response/patient/patient_response.dart';
import 'package:app/data/datasource/remote/util/api_client.dart';
import 'package:app/data/mapper/patient/patient_mapper.dart';
import 'package:app/domain/model/patient/patient.dart';

class PatientApiImpl extends PatientApi {
  final ApiClient _client;
  static const String patientsUrl = '/patients';

  PatientApiImpl({required ApiClient client}) : _client = client;

  @override
  Future<List<Patient>> getPatients({String? search}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null) queryParams['search'] = search;

      final response = await _client.get<List<dynamic>, List<Patient>>(
        path: patientsUrl,
        queryParameters: queryParams,
        converter: (jsonList) => jsonList
            .map((e) => PatientResponse.fromJson(e as Map<String, dynamic>).toPatient())
            .toList(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Patient> getPatientById({required String id}) async {
    try {
      final response = await _client.get<JSONObject, Patient>(
        path: '$patientsUrl/$id',
        converter: (json) => PatientResponse.fromJson(json).toPatient(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Patient> createPatient(CreatePatientRequest request) async {
    try {
      final response = await _client.post<JSONObject, Patient>(
        path: patientsUrl,
        data: request.toJson(),
        converter: (json) => PatientResponse.fromJson(json).toPatient(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Patient> updatePatient({required String id, required Map<String, dynamic> data}) async {
    try {
      final response = await _client.patch<JSONObject, Patient>(
        path: '$patientsUrl/$id',
        data: data,
        converter: (json) => PatientResponse.fromJson(json).toPatient(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deletePatient({required String id}) async {
    try {
      await _client.delete<JSONObject, dynamic>(
        path: '$patientsUrl/$id',
        converter: (json) => json,
      );
    } catch (e) {
      rethrow;
    }
  }
}
