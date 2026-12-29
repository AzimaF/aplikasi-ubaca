import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Handler background untuk FCM ketika HP layar mati atau berada di aplikasi lain.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Pesan notifikasi dari FCM otomatis ditampilkan oleh sistem Android/iOS.
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const _kNotificationsKey = 'notifications_enabled';
  static const _channelId = 'ubaca_daily_reminders';
  static const _channelName = 'Pengingat Belajar Ubaca';

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;

    try {
      tz_data.initializeTimeZones();
      // Default WIB (Asia/Jakarta)
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      await _localNotifications.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
      );

      // Minta izin notifikasi Android 13+ & iOS + FCM
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Tampilkan notifikasi saat pesan FCM datang di foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notif = message.notification;
        if (notif != null) {
          _showImmediateNotification(
            title: notif.title ?? 'Ubaca',
            body: notif.body ?? 'Yuk lanjutkan belajar membaca & menulis hari ini!',
          );
        }
      });

      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(_kNotificationsKey) ?? true;
      if (enabled) {
        await scheduleDailyReminders(alreadyStudiedToday: false);
      }
    } catch (_) {
      // Abaikan jika perangkat tidak mendukung salah satu plugin
    }
  }

  /// Simpan FCM Token user ke Firestore agar bisa dikirim push notification dari server/Firebase Console.
  Future<void> syncFcmToken(String uid) async {
    if (kIsWeb || uid.isEmpty) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'fcmToken': token,
          'fcmUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (_) {
      // ignore
    }
  }

  Future<void> _showImmediateNotification({
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Notifikasi pengingat belajar membaca & menulis Ubaca',
      importance: Importance.max,
      priority: Priority.high,
    );
    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(android: androidDetails),
    );
  }

  /// Jadwalkan 4 pengingat harian: 07:00, 13:00, 20:00, dan 23:00.
  /// Jika [alreadyStudiedToday] == true, pengingat hari ini dibatalkan dan dijadwalkan mulai besok.
  Future<void> scheduleDailyReminders({
    required bool alreadyStudiedToday,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await init();

    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_kNotificationsKey) ?? true;
    await _localNotifications.cancelAll();
    if (!enabled) return;

    const schedules = [
      (
        id: 700,
        hour: 7,
        title: 'Selamat Pagi! Waktunya Belajar 🌅',
        body: 'Yuk mulai pelajaran membaca & menulis Ubaca hari ini biar api rentetan tetap menyala!',
      ),
      (
        id: 1300,
        hour: 13,
        title: 'Pengingat Siang Ubaca 📖',
        body: 'Kamu belum belajar hari ini nih! Luangkan 5 menit untuk menyelesaikan 1 level yuk!',
      ),
      (
        id: 2000,
        hour: 20,
        title: 'Jangan Lupa Belajar Malam Ini ⭐',
        body: 'Hari ini belum belajar! Ayo kumpulkan bintang dan jaga api rentetan belajarmu!',
      ),
      (
        id: 2300,
        hour: 23,
        title: 'Kesempatan Terakhir Hari Ini! 🔥',
        body: 'Sebentar lagi ganti hari! Selesaikan 1 latihan singkat sekarang agar api belajarmu tidak padam!',
      ),
    ];

    final now = tz.TZDateTime.now(tz.local);

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Pengingat harian 07:00, 13:00, 20:00, dan 23:00',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    for (final s in schedules) {
      var target = tz.TZDateTime(tz.local, now.year, now.month, now.day, s.hour, 0);
      if (alreadyStudiedToday || !target.isAfter(now)) {
        target = target.add(const Duration(days: 1));
      }

      try {
        await _localNotifications.zonedSchedule(
          s.id,
          s.title,
          s.body,
          target,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {
        // ignore
      }
    }
  }

  Future<void> cancelAllReminders() async {
    if (kIsWeb) return;
    try {
      await _localNotifications.cancelAll();
    } catch (_) {
      // ignore
    }
  }
}

final notificationService = NotificationService();
