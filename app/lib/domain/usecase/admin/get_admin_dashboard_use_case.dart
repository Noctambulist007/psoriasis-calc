import 'package:app/domain/model/admin/admin_dashboard_stats.dart';
import 'package:app/domain/repository/admin_repository.dart';
import 'package:app/domain/util/failure.dart';
import 'package:app/domain/util/result.dart';

class GetAdminDashboardUseCase {
  final AdminRepository _adminRepository;

  GetAdminDashboardUseCase({required AdminRepository adminRepository})
      : _adminRepository = adminRepository;

  Future<Result<AdminDashboardStats>> call() async {
    return await _adminRepository
        .getDashboardStats()
        .then((stats) => Result.success(stats))
        .onError((Failure failure, stackTrace) => Result.failure(failure));
  }
}
