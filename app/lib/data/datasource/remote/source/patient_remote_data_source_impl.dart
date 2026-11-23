import 'package:app/data/datasource/remote/api/patient_api.dart';
import 'package:app/data/datasource/remote/model/request/patient/create_patient_request.dart';
import 'package:app/data/repository/source/remote/patient_remote_data_source.dart';
import 'package:app/domain/model/patient/patient.dart';

class PatientRemoteDataSourceImpl extends PatientRemoteDataSource {
  final PatientApi _patientApi;

  PatientRemoteDataSourceImpl({required PatientApi patientApi}) : _patientApi = patientApi;

  @override
  Future<List<Patient>> getPatients({String? search}) => _patientApi.getPatients(search: search);

  @override
  Future<Patient> getPatientById({required String id}) => _patientApi.getPatientById(id: id);

  @override
  Future<Patient> createPatient(CreatePatientRequest request) => _patientApi.createPatient(request);

  @override
  Future<Patient> updatePatient({required String id, required Map<String, dynamic> data}) =>
      _patientApi.updatePatient(id: id, data: data);

  @override
  Future<void> deletePatient({required String id}) => _patientApi.deletePatient(id: id);
}
