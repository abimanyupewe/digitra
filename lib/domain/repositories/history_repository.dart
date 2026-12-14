import '../entities/history_data.dart';
import '../entities/history_period.dart';

abstract interface class HistoryRepository {
  Future<HistoryData> loadHistory(HistoryPeriod period, {DateTime? now});
}
