import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';
import 'notification_service.dart';
import 'widget_service.dart';

class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  // User auth state
  bool isLoggedIn = false;
  String uid = '';
  String userEmail = '';
  String userName = 'Petualang Cilik';
  String username = '';
  String ageGroup = '5-6 Tahun';
  bool focusLatin = true;
  bool focusIqro = true;
  String selectedMascot = 'Ubaca';
  String userAvatar = 'face'; // face, face_3, pets, etc.
  String photoBase64 = ''; // Custom profile photo (base64 JPEG)

  // Real progress metrics (starts at 0, updated from real learning activity & synced with Firestore)
  int stars = 0;
  int completedLetters = 0;
  int currentStreak = 0;
  int currentLevel = 1;
  String lastStudyDate = ''; // YYYY-MM-DD
  bool isWritingTrack = false;
  String selectedLanguage = 'id'; // 'id' = Bahasa Indonesia, 'ar' = Bahasa Arab

  // Sound and settings
  bool musicEnabled = true;

  void setAuthenticatedUser({
    required String uid,
    required String email,
    required String name,
    String username = '',
    String ageGroup = '5-6 Tahun',
    bool focusLatin = true,
    bool focusIqro = true,
    String selectedMascot = 'Ubaca',
    String userAvatar = 'face',
    String photoBase64 = '',
    int stars = 0,
    int completedLetters = 0,
    int currentStreak = 0,
    int currentLevel = 1,
    String lastStudyDate = '',
  }) {
    isLoggedIn = true;
    this.uid = uid;
    userEmail = email.trim();
    userName = name.trim().isNotEmpty ? name.trim() : 'Petualang Cilik';
    this.username = username.trim();
    this.ageGroup = ageGroup;
    this.focusLatin = focusLatin;
    this.focusIqro = focusIqro;
    this.selectedMascot = selectedMascot;
    this.userAvatar = userAvatar;
    this.photoBase64 = photoBase64;
    this.stars = stars;
    this.completedLetters = completedLetters;
    this.currentStreak = currentStreak;
    this.currentLevel = currentLevel;
    this.lastStudyDate = lastStudyDate;
    notifyListeners();
    _syncMobileWidgetAndReminders();
  }

  bool get hasStudiedToday => lastStudyDate == _formatDate(DateTime.now());

  /// Akun developer/admin (Fauzan Azima) dapat membuka seluruh level & materi untuk preview.
  bool get isDeveloperAccount =>
      userEmail.trim().toLowerCase() == 'azzamfauzan21@gmail.com' ||
      userName.trim().toLowerCase() == 'fauzan azima';

  void _syncMobileWidgetAndReminders() {
    _saveLocalProgress();
    WidgetService.updateStreakWidget(
      streak: currentStreak,
      stars: stars,
      studiedToday: hasStudiedToday,
    );
    if (uid.isNotEmpty) {
      notificationService.syncFcmToken(uid);
      notificationService.scheduleDailyReminders(
        alreadyStudiedToday: hasStudiedToday,
      );
    }
  }

  Future<void> _saveLocalProgress() async {
    if (uid.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('progress_${uid}_stars', stars);
      await prefs.setInt('progress_${uid}_letters', completedLetters);
      await prefs.setInt('progress_${uid}_streak', currentStreak);
      await prefs.setInt('progress_${uid}_level', currentLevel);
      await prefs.setString('progress_${uid}_lastDate', lastStudyDate);
    } catch (_) {
      // ignore
    }
  }

  Future<void> restoreLocalProgressIfHigher(String userUid) async {
    if (userUid.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final localLetters = prefs.getInt('progress_${userUid}_letters') ?? 0;
      final localStars = prefs.getInt('progress_${userUid}_stars') ?? 0;
      final localStreak = prefs.getInt('progress_${userUid}_streak') ?? 0;
      final localLevel = prefs.getInt('progress_${userUid}_level') ?? 1;
      final localDate = prefs.getString('progress_${userUid}_lastDate') ?? '';

      if (localLetters > completedLetters || localStars > stars) {
        completedLetters = localLetters > completedLetters ? localLetters : completedLetters;
        stars = localStars > stars ? localStars : stars;
        currentStreak = localStreak > currentStreak ? localStreak : currentStreak;
        currentLevel = localLevel > currentLevel ? localLevel : currentLevel;
        if (lastStudyDate.isEmpty && localDate.isNotEmpty) {
          lastStudyDate = localDate;
        }
        notifyListeners();
        authService.syncProgress();
        _syncMobileWidgetAndReminders();
      }
    } catch (_) {
      // ignore
    }
  }

  void logout() {
    isLoggedIn = false;
    uid = '';
    userEmail = '';
    userName = 'Petualang Cilik';
    username = '';
    ageGroup = '5-6 Tahun';
    focusLatin = true;
    focusIqro = true;
    selectedMascot = 'Ubaca';
    userAvatar = 'face';
    photoBase64 = '';
    stars = 0;
    completedLetters = 0;
    currentStreak = 0;
    currentLevel = 1;
    lastStudyDate = '';
    notifyListeners();
  }

  void addStars(int count) {
    stars += count;
    notifyListeners();
    authService.syncProgress();
    _syncMobileWidgetAndReminders();
  }

  String _formatDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  bool _updateDailyStreak() {
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final today = _formatDate(todayDate);

    // Api pembelajaran hanya menyala sekali di hari yang sama
    if (lastStudyDate == today) {
      if (currentStreak == 0) {
        currentStreak = 1;
        return true;
      }
      return false;
    }

    if (lastStudyDate.isNotEmpty) {
      final parsed = DateTime.tryParse(lastStudyDate);
      if (parsed != null) {
        final lastDate = DateTime(parsed.year, parsed.month, parsed.day);
        final diffDays = todayDate.difference(lastDate).inDays;
        // diffDays == 1: konsisten tiap hari
        // diffDays == 2: toleransi lupa 1 hari (masih bisa dilanjutkan)
        if (diffDays == 1 || diffDays == 2) {
          currentStreak += 1;
          lastStudyDate = today;
          return true;
        }
      }
    }

    // Pertama kali belajar atau lewat dari 1 hari lupa -> mulai dari 1 lagi
    currentStreak = 1;
    lastStudyDate = today;
    return true;
  }

  /// Mengembalikan `true` jika rentetan api (streak) hari ini baru saja dimulai / bertambah.
  bool completeLetter() {
    completedLetters++;
    stars += 10;
    currentLevel = (completedLetters ~/ 5) + 1;
    final streakUpdated = _updateDailyStreak();
    notifyListeners();
    authService.syncProgress();
    _syncMobileWidgetAndReminders();
    return streakUpdated;
  }

  void setMascot(String mascot) {
    selectedMascot = mascot;
    notifyListeners();
    authService.syncProgress();
  }

  void setAvatar(String avatar) {
    userAvatar = avatar;
    photoBase64 = '';
    notifyListeners();
    authService.syncProgress();
  }

  void setProfilePhoto(String base64Image) {
    photoBase64 = base64Image;
    notifyListeners();
    authService.syncProgress();
  }

  void setUsername(String newUsername) {
    username = newUsername.trim();
    userName = newUsername.trim();
    notifyListeners();
  }

  void setWritingTrack(bool writing) {
    isWritingTrack = writing;
    notifyListeners();
  }

  void setLanguage(String langCode) {
    if (selectedLanguage == langCode) return;
    selectedLanguage = langCode;
    notifyListeners();
    authService.syncProgress();
  }

  void toggleMusic(bool enabled) {
    musicEnabled = enabled;
    notifyListeners();
  }
}

final appState = AppState();
