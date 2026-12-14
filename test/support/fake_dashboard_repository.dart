import 'package:digitra/domain/entities/dashboard_data.dart';
import 'package:digitra/domain/repositories/dashboard_repository.dart';

class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository({required this.data, this.delay = Duration.zero});

  DashboardData data;
  Object? error;
  Duration delay;
  int calls = 0;

  @override
  Future<DashboardData> loadDashboard({DateTime? now}) async {
    calls++;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (error != null) throw error!;
    return data;
  }
}
