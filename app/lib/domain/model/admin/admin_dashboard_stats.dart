class AdminDashboardStats {
  final int totalUsers;
  final int totalPatients;
  final int totalAssessments;
  final int totalReports;
  final int guestSessionsCount;
  final double averagePasiScore;
  final double averageBsaScore;
  final Map<String, int> topComorbidities;

  const AdminDashboardStats({
    required this.totalUsers,
    required this.totalPatients,
    required this.totalAssessments,
    required this.totalReports,
    required this.guestSessionsCount,
    required this.averagePasiScore,
    required this.averageBsaScore,
    required this.topComorbidities,
  });
}
