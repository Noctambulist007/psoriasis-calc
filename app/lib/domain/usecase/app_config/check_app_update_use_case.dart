import 'package:app/domain/model/app_config/app_version_policy.dart';
import 'package:app/domain/repository/app_config_repository.dart';

class CheckAppUpdateUseCase {
  final AppConfigRepository repository;

  CheckAppUpdateUseCase({required this.repository});

  Future<AppUpdateCheckResult> call() {
    return repository.checkUpdate();
  }
}
