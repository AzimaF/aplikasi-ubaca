import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../firebase_options.dart';
import 'app_state.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  bool get isReady => DefaultFirebaseOptions.isConfigured;

  User? get currentUser => isReady ? _auth.currentUser : null;

  bool get hasPasswordProvider {
    final user = currentUser;
    if (user == null) return false;
    return user.providerData.any((p) => p.providerId == 'password');
  }

  Stream<User?> get authStateChanges =>
      isReady ? _auth.authStateChanges() : const Stream<User?>.empty();

  void _ensureConfigured() {
    if (!isReady) {
      throw AuthException(
        'Konfigurasi Firebase belum diisi. Silakan isi API Key & Project ID di lib/firebase_options.dart.',
      );
    }
  }

  /// Login / Daftar langsung menggunakan akun Google asli (Firebase Auth).
  Future<User> signInWithGoogle() async {
    _ensureConfigured();
    try {
      final googleProvider = GoogleAuthProvider();
      googleProvider.setCustomParameters({'prompt': 'select_account'});

      final UserCredential credential = kIsWeb
          ? await _auth.signInWithPopup(googleProvider)
          : await _auth.signInWithProvider(googleProvider);

      final user = credential.user;
      if (user == null) {
        throw AuthException('Gagal mendapatkan data akun Google.');
      }

      await _ensureUserDocument(
        user,
        name: user.displayName,
      );
      await loadUserProfile(user);
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Gagal masuk dengan Google: $e');
    }
  }

  /// Daftar akun baru menggunakan Email & Kata Sandi + simpan profil ke Firestore.
  Future<User> registerWithEmail({
    required String email,
    required String password,
    String name = '',
    String ageGroup = '5-6 Tahun',
    bool focusLatin = true,
    bool focusIqro = true,
  }) async {
    _ensureConfigured();
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw AuthException('Gagal membuat akun baru.');
      }

      final prefix = email.trim().split('@').first;
      final derivedName = prefix.isNotEmpty
          ? prefix[0].toUpperCase() + prefix.substring(1).replaceAll('.', ' ')
          : 'Petualang Cilik';
      final displayName = name.trim().isNotEmpty ? name.trim() : derivedName;
      await user.updateDisplayName(displayName);

      await _db.collection('users').doc(user.uid).set({
        'email': user.email ?? email.trim(),
        'name': displayName,
        'ageGroup': ageGroup,
        'focusLatin': focusLatin,
        'focusIqro': focusIqro,
        'selectedMascot': 'Ubaca',
        'userAvatar': 'face',
        'stars': 0,
        'completedLetters': 0,
        'currentStreak': 0,
        'currentLevel': 1,
        'lastStudyDate': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await loadUserProfile(user);
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Gagal mendaftar: $e');
    }
  }

  /// Login menggunakan Email atau Username + Kata Sandi.
  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _ensureConfigured();
    try {
      String resolvedEmail = email.trim();

      // Jika input tidak mengandung '@', anggap sebagai username dan cari emailnya di Firestore
      if (!resolvedEmail.contains('@')) {
        final lookup = await _db
            .collection('usernames')
            .doc(resolvedEmail.toLowerCase())
            .get();
        if (!lookup.exists || lookup.data()?['email'] == null) {
          throw AuthException(
            'Username "$resolvedEmail" tidak ditemukan. Periksa kembali atau masuk dengan email.',
          );
        }
        resolvedEmail = (lookup.data()!['email'] as String).trim();
      }

      final credential = await _auth.signInWithEmailAndPassword(
        email: resolvedEmail,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw AuthException('Gagal masuk ke akun.');
      }

      await _ensureUserDocument(user);
      await loadUserProfile(user);
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Gagal masuk: $e');
    }
  }

  /// Ganti username unik dan simpan mapping ke Firestore agar bisa dipakai login.
  Future<void> updateUsername(String newUsername) async {
    _ensureConfigured();
    final user = _auth.currentUser;
    if (user == null || user.email == null || user.email!.isEmpty) {
      throw AuthException('Akun tidak ditemukan. Silakan masuk ulang.');
    }

    final trimmed = newUsername.trim();
    final lower = trimmed.toLowerCase();

    if (trimmed.length < 3) {
      throw AuthException('Username minimal 3 karakter.');
    }
    if (trimmed.contains('@')) {
      throw AuthException('Username tidak boleh mengandung karakter @.');
    }

    try {
      final usernameDocRef = _db.collection('usernames').doc(lower);
      final existing = await usernameDocRef.get();
      if (existing.exists && existing.data()?['uid'] != user.uid) {
        throw AuthException('Username "$trimmed" sudah dipakai pengguna lain. Pilih username lain.');
      }

      // Hapus mapping username lama jika berbeda
      final oldLower = appState.username.trim().toLowerCase();
      if (oldLower.isNotEmpty && oldLower != lower) {
        final oldRef = _db.collection('usernames').doc(oldLower);
        final oldDoc = await oldRef.get();
        if (oldDoc.exists && oldDoc.data()?['uid'] == user.uid) {
          await oldRef.delete();
        }
      }

      // Simpan mapping username baru -> email & uid
      await usernameDocRef.set({
        'uid': user.uid,
        'email': user.email!,
        'username': trimmed,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Perbarui profil di koleksi users & Firebase Auth displayName
      await _db.collection('users').doc(user.uid).set({
        'username': trimmed,
        'usernameLower': lower,
        'name': trimmed,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await user.updateDisplayName(trimmed);
      appState.setUsername(trimmed);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Gagal mengganti username: $e');
    }
  }

  /// Keluar dari Firebase Auth dan reset state aplikasi.
  Future<void> signOut() async {
    if (isReady) {
      await _auth.signOut();
    }
    appState.logout();
  }

  /// Kirim email reset kata sandi via Firebase Authentication.
  Future<void> sendPasswordResetEmail(String email) async {
    _ensureConfigured();
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Gagal mengirim email reset kata sandi: $e');
    }
  }

  /// Buat atau ganti kata sandi khusus aplikasi Ubaca (tidak mengubah sandi akun Google).
  Future<void> setOrUpdateAppPassword({
    String? currentPassword,
    required String newPassword,
  }) async {
    _ensureConfigured();
    final user = _auth.currentUser;
    if (user == null || user.email == null || user.email!.isEmpty) {
      throw AuthException('Akun tidak ditemukan. Silakan masuk ulang.');
    }

    try {
      if (!hasPasswordProvider) {
        // User sebelumnya hanya login via Google -> tambahkan password khusus aplikasi
        final cred = EmailAuthProvider.credential(
          email: user.email!,
          password: newPassword,
        );
        try {
          await user.linkWithCredential(cred);
        } on FirebaseAuthException catch (e) {
          if (e.code == 'requires-recent-login') {
            final googleProvider = GoogleAuthProvider();
            if (kIsWeb) {
              await user.reauthenticateWithPopup(googleProvider);
            } else {
              await user.reauthenticateWithProvider(googleProvider);
            }
            await user.linkWithCredential(cred);
          } else {
            rethrow;
          }
        }
      } else {
        // User sudah punya password aplikasi -> verifikasi sandi lama lalu perbarui
        if (currentPassword != null && currentPassword.isNotEmpty) {
          final cred = EmailAuthProvider.credential(
            email: user.email!,
            password: currentPassword,
          );
          await user.reauthenticateWithCredential(cred);
        }
        await user.updatePassword(newPassword);
      }
      await user.reload();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw AuthException('Kata sandi lama salah. Silakan periksa kembali.');
      }
      if (e.code == 'requires-recent-login') {
        throw AuthException(
          'Demi keamanan, silakan keluar lalu masuk kembali sebelum mengganti kata sandi.',
        );
      }
      throw AuthException(_mapFirebaseError(e));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Gagal menyimpan kata sandi: $e');
    }
  }

  /// Pastikan dokumen user ada di Firestore (misal saat pertama kali login Google).
  Future<void> _ensureUserDocument(User user, {String? name}) async {
    final docRef = _db.collection('users').doc(user.uid);
    final snapshot = await docRef.get();
    if (!snapshot.exists) {
      final derivedName = (name != null && name.trim().isNotEmpty)
          ? name.trim()
          : (user.displayName != null && user.displayName!.trim().isNotEmpty)
              ? user.displayName!.trim()
              : (user.email?.split('@').first ?? 'Petualang Cilik');

      await docRef.set({
        'email': user.email ?? '',
        'name': derivedName,
        'ageGroup': '5-6 Tahun',
        'focusLatin': true,
        'focusIqro': true,
        'selectedMascot': 'Ubaca',
        'userAvatar': 'face',
        'stars': 0,
        'completedLetters': 0,
        'currentStreak': 0,
        'currentLevel': 1,
        'lastStudyDate': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Muat data profil & progres anak dari Firestore ke AppState.
  Future<void> loadUserProfile(User user) async {
    if (!isReady) return;
    try {
      final doc = await _db.collection('users').doc(user.uid).get();
      final data = doc.data();
      final resolvedName =
          (data?['name'] as String?) ?? user.displayName ?? 'Petualang Cilik';
      final storedUsername = (data?['username'] as String?) ?? '';
      final resolvedUsername =
          storedUsername.trim().isNotEmpty ? storedUsername.trim() : resolvedName;

      // Pastikan mapping username -> email tersedia di Firestore agar langsung bisa dipakai login
      if (resolvedUsername.isNotEmpty &&
          !resolvedUsername.contains('@') &&
          (user.email?.isNotEmpty ?? false)) {
        final lower = resolvedUsername.toLowerCase();
        final mapRef = _db.collection('usernames').doc(lower);
        final mapDoc = await mapRef.get();
        if (!mapDoc.exists) {
          await mapRef.set({
            'uid': user.uid,
            'email': user.email!,
            'username': resolvedUsername,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      appState.setAuthenticatedUser(
        uid: user.uid,
        email: user.email ?? (data?['email'] as String? ?? ''),
        name: resolvedName,
        username: resolvedUsername,
        ageGroup: (data?['ageGroup'] as String?) ?? '5-6 Tahun',
        focusLatin: (data?['focusLatin'] as bool?) ?? true,
        focusIqro: (data?['focusIqro'] as bool?) ?? true,
        selectedMascot: (data?['selectedMascot'] as String?) ?? 'Ubaca',
        userAvatar: (data?['userAvatar'] as String?) ?? 'face',
        photoBase64: (data?['photoBase64'] as String?) ?? '',
        stars: (data?['stars'] as num?)?.toInt() ?? 0,
        completedLetters: (data?['completedLetters'] as num?)?.toInt() ?? 0,
        currentStreak: (data?['currentStreak'] as num?)?.toInt() ?? 0,
        currentLevel: (data?['currentLevel'] as num?)?.toInt() ?? 1,
        lastStudyDate: (data?['lastStudyDate'] as String?) ?? '',
      );
      await appState.restoreLocalProgressIfHigher(user.uid);
    } catch (_) {
      // Fallback ke data dasar FirebaseAuth + progres lokal jika Firestore sedang offline
      appState.setAuthenticatedUser(
        uid: user.uid,
        email: user.email ?? '',
        name: user.displayName ?? 'Petualang Cilik',
      );
      await appState.restoreLocalProgressIfHigher(user.uid);
    }
  }

  /// Simpan perubahan progres belajar ke Firestore.
  Future<void> syncProgress() async {
    if (!isReady || appState.uid.isEmpty) return;
    try {
      await _db.collection('users').doc(appState.uid).set({
        'stars': appState.stars,
        'completedLetters': appState.completedLetters,
        'currentStreak': appState.currentStreak,
        'currentLevel': appState.currentLevel,
        'lastStudyDate': appState.lastStudyDate,
        'selectedMascot': appState.selectedMascot,
        'userAvatar': appState.userAvatar,
        'photoBase64': appState.photoBase64,
        'selectedLanguage': appState.selectedLanguage,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Abaikan sementara jika sedang offline
    }
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
        return 'Akun dengan email tersebut belum terdaftar. Silakan daftar terlebih dahulu.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah. Silakan periksa kembali.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk menggunakan akun tersebut.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Login Google dibatalkan.';
      case 'popup-blocked':
        return 'Popup Google diblokir oleh browser. Izinkan popup lalu coba lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
      case 'operation-not-allowed':
        return 'Metode login ini belum diaktifkan di Firebase Console.';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi (${e.code}).';
    }
  }
}

final authService = AuthService();
