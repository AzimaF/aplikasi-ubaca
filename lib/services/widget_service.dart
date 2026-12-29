import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:home_widget/home_widget.dart';

class WidgetService {
  static const _androidWidgetName = 'StreakWidgetProvider';

  /// Memperbarui data Widget Rentetan Api di Home Screen HP Android.
  static Future<void> updateStreakWidget({
    required int streak,
    required int stars,
    required bool studiedToday,
  }) async {
    if (kIsWeb) return;
    try {
      await HomeWidget.saveWidgetData<int>('streak_days', streak);
      await HomeWidget.saveWidgetData<int>('total_stars', stars);
      await HomeWidget.saveWidgetData<bool>('studied_today', studiedToday);
      await HomeWidget.saveWidgetData<String>(
        'streak_status',
        studiedToday ? 'Hebat! Lanjut besok!' : 'Yuk mulai belajar!',
      );
      await HomeWidget.updateWidget(androidName: _androidWidgetName);
    } catch (_) {
      // Abaikan jika widget belum dipasang di Home Screen
    }
  }
}
