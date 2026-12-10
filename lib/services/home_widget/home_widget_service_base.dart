/// Android home-screen widget bridge. Other platforms use a no-op.
abstract interface class HomeWidgetService {
  bool get supported;

  Future<void> update({
    required int daysRemaining,
    required int percentLived,
    required int horizonYears,
    required String birthdate,
  });

  Future<void> clear();
}
