import 'package:app/data/datasource/remote/model/request/patient/create_patient_request.dart';
import 'package:app/data/repository/source/remote/patient_remote_data_source.dart';
import 'package:app/domain/model/patient/patient.dart';
import 'package:app/domain/repository/patient_repository.dart';

class PatientRepositoryImpl implements PatientRepository {
  final PatientRemoteDataSource patientRemoteDataSource;

  PatientRepositoryImpl({required this.patientRemoteDataSource});

  @override
  Future<List<Patient>> getPatients({String? search}) =>
      patientRemoteDataSource.getPatients(search: search);

  @override
  Future<Patient> getPatientById({required String id}) =>
      patientRemoteDataSource.getPatientById(id: id);

  @override
  Future<Patient> createPatient({
    required String name,
    String? mobileNumber,
    String? gender,
    DateTime? dateOfBirth,
    String? category,
    String? subcategory,
    String? firstTreatment,
    String? secondTreatment,
    dynamic additionalTreatments,
    String? notes,
    List<String>? previousTreatments,
  }) {
    final request = CreatePatientRequest(
      name: name,
      mobileNumber: mobileNumber,
      gender: gender,
      dateOfBirth: dateOfBirth?.toIso8601String(),
      category: category,
      subcategory: subcategory,
      firstTreatment: firstTreatment,
      secondTreatment: secondTreatment,
      additionalTreatments: additionalTreatments,
      notes: notes,
      previousTreatments: previousTreatments,
    );
    return patientRemoteDataSource.createPatient(request);
  }

  @override
  Future<Patient> updatePatient({
    required String id,
    String? name,
    String? mobileNumber,
    String? gender,
    DateTime? dateOfBirth,
    String? category,
    String? subcategory,
    String? firstTreatment,
    String? secondTreatment,
    dynamic additionalTreatments,
    String? notes,
    List<String>? previousTreatments,
  }) {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (mobileNumber != null) data['mobileNumber'] = mobileNumber;
    if (gender != null) data['gender'] = gender;
    if (dateOfBirth != null) data['dateOfBirth'] = dateOfBirth.toIso8601String();
    if (category != null) data['category'] = category;
    if (subcategory != null) data['subcategory'] = subcategory;
    if (firstTreatment != null) data['firstTreatment'] = firstTreatment;
    if (secondTreatment != null) data['secondTreatment'] = secondTreatment;
    if (additionalTreatments != null) data['additionalTreatments'] = additionalTreatments;
    if (notes != null) data['notes'] = notes;
    if (previousTreatments != null) data['previousTreatments'] = previousTreatments;

    return patientRemoteDataSource.updatePatient(id: id, data: data);
  }

  @override
  Future<void> deletePatient({required String id}) {
    return patientRemoteDataSource.deletePatient(id: id);
  }
}
