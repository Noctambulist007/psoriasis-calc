import 'package:app/data/repository/source/remote/admin_remote_data_source.dart';
import 'package:app/domain/model/admin/admin_dashboard_stats.dart';
import 'package:app/domain/repository/admin_repository.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminRemoteDataSource adminRemoteDataSource;

  AdminRepositoryImpl({required this.adminRemoteDataSource});

  @override
  Future<AdminDashboardStats> getDashboardStats() => adminRemoteDataSource.getDashboardStats();
}
