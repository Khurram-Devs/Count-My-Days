import 'dart:io';

import 'package:home_widget/home_widget.dart';

import 'home_widget_service_base.dart';

const String _provider =
    'io.github.khurramdevs.stillliving.StilllivingWidgetProvider';

HomeWidgetService createHomeWidgetService() => AndroidHomeWidgetService();

class AndroidHomeWidgetService implements HomeWidgetService {
  @override
  bool get supported => Platform.isAndroid;

  @override
  Future<void> update({
    required int daysRemaining,
    required int percentLived,
    required int horizonYears,
    required String birthdate,
  }) async {
    if (!supported) {
      return;
    }
    await HomeWidget.saveWidgetData<int>('days_remaining', daysRemaining);
    await HomeWidget.saveWidgetData<int>('percent_lived', percentLived);
    await HomeWidget.saveWidgetData<int>('horizon_years', horizonYears);
    await HomeWidget.saveWidgetData<String>('birthdate', birthdate);
    await HomeWidget.saveWidgetData<bool>('widget_ready', true);
    await HomeWidget.updateWidget(qualifiedAndroidName: _provider);
  }

  @override
  Future<void> clear() async {
    if (!supported) {
      return;
    }
    await HomeWidget.saveWidgetData<bool>('widget_ready', false);
    await HomeWidget.updateWidget(qualifiedAndroidName: _provider);
  }
}
