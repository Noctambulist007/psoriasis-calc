import 'dart:io';
import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/repository/auth_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class UploadDoctorAvatarUseCase {
  final AuthRepository _authRepository;

  UploadDoctorAvatarUseCase({required AuthRepository authRepository})
      : _authRepository = authRepository;

  Future<Result<UserSession>> call(File imageFile) async {
    return await _authRepository
        .uploadAvatar(imageFile)
        .then((session) => Result.success(session))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}
