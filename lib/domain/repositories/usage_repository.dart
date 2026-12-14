import '../entities/collection_result.dart';

abstract interface class UsageRepository {
  Future<CollectionResult> collectUsage({DateTime? now});
}
