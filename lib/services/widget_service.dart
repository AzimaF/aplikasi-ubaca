import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:home_widget/home_widget.dart';

class WidgetService {
  static const _androidWidgetName = 'StreakWidgetProvider';
  static const _qualifiedAndroidName = 'com.example.ubaca.StreakWidgetProvider';

  /// Memperbarui data Widget Rentetan Api di Home Screen HP Android.
  static Future<void> updateStreakWidget({
    required int streak,
    required int stars,
    required bool studiedToday,
  }) async {
    if (kIsWeb) return;
    try {
      await HomeWidget.saveWidgetData<String>('streak_days_str', '$streak');
      await HomeWidget.saveWidgetData<String>('total_stars_str', '$stars');
      await HomeWidget.saveWidgetData<bool>('studied_today', studiedToday);
      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        androidName: _androidWidgetName,
        qualifiedAndroidName: _qualifiedAndroidName,
      );
    } catch (_) {
      // Abaikan jika widget belum dipasang di Home Screen
    }
  }
}
