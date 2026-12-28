import 'package:flutter/material.dart';
import 'auth_service.dart';

class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  // User auth state
  bool isLoggedIn = false;
  String uid = '';
  String userEmail = '';
  String userName = 'Petualang Cilik';
  String ageGroup = '5-6 Tahun';
  bool focusLatin = true;
  bool focusIqro = true;
  String selectedMascot = 'Ubaca';
  String userAvatar = 'face'; // face, face_3, pets, etc.
  String photoBase64 = ''; // Custom profile photo (base64 JPEG)

  // Real progress metrics (starts at 0 as requested, no fake static numbers)
  int stars = 0;
  int completedLetters = 0;
  int currentStreak = 1;
  int currentLevel = 1;
  bool isWritingTrack = false;

  // Sound and settings
  bool musicEnabled = true;

  void setAuthenticatedUser({
    required String uid,
    required String email,
    required String name,
    String ageGroup = '5-6 Tahun',
    bool focusLatin = true,
    bool focusIqro = true,
    String selectedMascot = 'Ubaca',
    String userAvatar = 'face',
    String photoBase64 = '',
    int stars = 0,
    int completedLetters = 0,
    int currentStreak = 1,
    int currentLevel = 1,
  }) {
    isLoggedIn = true;
    this.uid = uid;
    userEmail = email.trim();
    userName = name.trim().isNotEmpty ? name.trim() : 'Petualang Cilik';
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
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    uid = '';
    userEmail = '';
    userName = 'Petualang Cilik';
    ageGroup = '5-6 Tahun';
    focusLatin = true;
    focusIqro = true;
    selectedMascot = 'Ubaca';
    userAvatar = 'face';
    photoBase64 = '';
    stars = 0;
    completedLetters = 0;
    currentStreak = 1;
    currentLevel = 1;
    notifyListeners();
  }

  void addStars(int count) {
    stars += count;
    notifyListeners();
    authService.syncProgress();
  }

  void completeLetter() {
    completedLetters++;
    stars += 10;
    notifyListeners();
    authService.syncProgress();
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

  void setWritingTrack(bool writing) {
    isWritingTrack = writing;
    notifyListeners();
  }

  void toggleMusic(bool enabled) {
    musicEnabled = enabled;
    notifyListeners();
  }
}

final appState = AppState();
