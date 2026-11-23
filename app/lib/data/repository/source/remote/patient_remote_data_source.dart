import 'package:app/data/datasource/remote/model/request/patient/create_patient_request.dart';
import 'package:app/domain/model/patient/patient.dart';

abstract class PatientRemoteDataSource {
  Future<List<Patient>> getPatients({String? search});
  Future<Patient> getPatientById({required String id});
  Future<Patient> createPatient(CreatePatientRequest request);
  Future<Patient> updatePatient({required String id, required Map<String, dynamic> data});
  Future<void> deletePatient({required String id});
}
