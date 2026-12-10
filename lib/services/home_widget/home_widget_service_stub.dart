import 'home_widget_service_base.dart';

HomeWidgetService createHomeWidgetService() => const NoopHomeWidgetService();

class NoopHomeWidgetService implements HomeWidgetService {
  const NoopHomeWidgetService();

  @override
  bool get supported => false;

  @override
  Future<void> update({
    required int daysRemaining,
    required int percentLived,
    required int horizonYears,
    required String birthdate,
  }) async {}

  @override
  Future<void> clear() async {}
}
