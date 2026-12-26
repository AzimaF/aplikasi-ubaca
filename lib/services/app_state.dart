import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  // User auth state
  bool isLoggedIn = false;
  String userEmail = '';
  String userName = 'Petualang Cilik';
  String selectedMascot = 'Ubaca';
  String userAvatar = 'face'; // face, face_3, pets, etc.

  // Real progress metrics (starts at 0 as requested, no fake static numbers)
  int stars = 0;
  int completedLetters = 0;
  int currentStreak = 1;
  int currentLevel = 1;
  bool isWritingTrack = false;

  // Sound and settings
  bool musicEnabled = true;

  void loginWithGmail(String email, {String? name}) {
    isLoggedIn = true;
    userEmail = email.trim();
    if (name != null && name.trim().isNotEmpty) {
      userName = name.trim();
    } else {
      // Derive friendly name from email before '@'
      final prefix = email.split('@').first;
      if (prefix.isNotEmpty) {
        userName = prefix[0].toUpperCase() + prefix.substring(1).replaceAll('.', ' ');
      } else {
        userName = 'Adik Budi';
      }
    }
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    userEmail = '';
    userName = 'Petualang Cilik';
    stars = 0;
    completedLetters = 0;
    notifyListeners();
  }

  void addStars(int count) {
    stars += count;
    notifyListeners();
  }

  void completeLetter() {
    completedLetters++;
    stars += 10;
    notifyListeners();
  }

  void setMascot(String mascot) {
    selectedMascot = mascot;
    notifyListeners();
  }

  void setAvatar(String avatar) {
    userAvatar = avatar;
    notifyListeners();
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
