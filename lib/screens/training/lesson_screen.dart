import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../services/app_state.dart';

enum SubExerciseType { intro, multipleChoice, buildWord, tracing }

class SubExercise {
  final SubExerciseType type;
  final String prompt;
  final String mainSymbol;
  final String helperText;
  final List<String> options;
  final String correctAnswer;
  final List<String> wordTiles;
  final String ttsText;
  final List<String> expectedVoiceKeywords;
  final bool isRemedial;

  const SubExercise({
    required this.type,
    required this.prompt,
    required this.mainSymbol,
    this.helperText = '',
    this.options = const [],
    this.correctAnswer = '',
    this.wordTiles = const [],
    this.ttsText = '',
    this.expectedVoiceKeywords = const [],
    this.isRemedial = false,
  });

  SubExercise asRemedial() => SubExercise(
        type: type,
        prompt: prompt,
        mainSymbol: mainSymbol,
        helperText: helperText,
        options: options,
        correctAnswer: correctAnswer,
        wordTiles: wordTiles,
        ttsText: ttsText,
        expectedVoiceKeywords: expectedVoiceKeywords,
        isRemedial: true,
      );
}

class LessonScreen extends StatefulWidget {
  final int levelId;
  final String levelTitle;
  final bool isArabic;
  final bool isWriting;

  const LessonScreen({
    super.key,
    required this.levelId,
    required this.levelTitle,
    required this.isArabic,
    required this.isWriting,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final List<SubExercise> _exercises;
  late final int _initialExerciseCount;
  int _currentIndex = 0;
  int _correctCount = 0;
  int _solvedCount = 0;

  // Interactive states
  String? _selectedOption;
  final List<String> _builtTiles = [];
  final List<Offset?> _strokePoints = [];
  bool _checked = false;
  bool _isCorrect = false;

  // Voice TTS & STT states
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();
  bool _isSpeaking = false;
  bool _isListening = false;
  bool _voiceMatched = false;
  bool _hasSpokenAttempt = false;
  String _recognizedText = '';
  String? _voiceFeedback;

  @override
  void initState() {
    super.initState();
    _exercises = List<SubExercise>.from(_generateExercises());
    _initialExerciseCount = _exercises.length;
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage(widget.isArabic ? 'ar-SA' : 'id-ID');
    // Kecepatan sedang/natural: 0.72 di Web, 0.42 di HP Android/iOS
    await _tts.setSpeechRate(kIsWeb ? 0.72 : 0.42);
    await _tts.setPitch(1.0);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  @override
  void dispose() {
    _tts.stop();
    _stt.stop();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    if (text.isEmpty) return;
    setState(() => _isSpeaking = true);
    try {
      await _tts.stop();
      await _tts.setLanguage(widget.isArabic ? 'ar-SA' : 'id-ID');
      await _tts.setSpeechRate(kIsWeb ? 0.72 : 0.42);
      await _tts.setVolume(1.0);
      await _tts.speak(text);
    } catch (_) {
      if (mounted) setState(() => _isSpeaking = false);
    }
    // Safety reset agar tombol tidak pernah nyangkut di "Memutar..." pada Web Chrome
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isSpeaking) {
        setState(() => _isSpeaking = false);
      }
    });
  }

  bool _isVoiceExactMatch(String spokenRaw, List<String> expectedList) {
    final normalized = spokenRaw
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (normalized.isEmpty) return false;
    final compact = normalized.replaceAll(' ', '');

    for (final kw in expectedList) {
      final kwNorm = kw.toLowerCase().trim();
      final kwCompact = kwNorm.replaceAll(' ', '');
      if (normalized == kwNorm || compact == kwCompact) {
        return true;
      }
    }
    return false;
  }

  Future<void> _toggleListen(SubExercise ex) async {
    if (_isListening) {
      await _stt.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    final available = await _stt.initialize(
      onStatus: (status) {
        if ((status == 'done' || status == 'notListening') && mounted) {
          setState(() => _isListening = false);
        }
      },
      onError: (err) {
        if (mounted) {
          setState(() {
            _isListening = false;
            _voiceFeedback = 'Mikrofon tidak menangkap suara. Coba ucapkan lebih jelas.';
          });
        }
      },
    );

    if (!available) {
      if (mounted) {
        setState(() {
          _voiceFeedback = 'Mikrofon tidak tersedia atau izin ditolak. Izinkan akses mikrofon di browser/HP.';
        });
      }
      return;
    }

    setState(() {
      _isListening = true;
      _recognizedText = '';
      _voiceFeedback = 'Mendengarkan... silakan ucapkan sekarang 🎤';
    });

    await _stt.listen(
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.confirmation,
      ),
      onResult: (result) {
        final spoken = result.recognizedWords.trim();
        if (!mounted) return;
        final matched = _isVoiceExactMatch(spoken, ex.expectedVoiceKeywords);
        setState(() {
          _recognizedText = spoken;
          if (spoken.isNotEmpty) _hasSpokenAttempt = true;
          if (matched) {
            _voiceMatched = true;
            _isListening = false;
            _voiceFeedback = 'Benar! Pelafalanmu tepat! 🎉';
            _stt.stop();
          } else if (result.finalResult) {
            _voiceMatched = false;
            _isListening = false;
            _voiceFeedback = spoken.isEmpty
                ? 'Suara belum terdengar. Coba klik mikrofon dan ucapkan lagi!'
                : 'Salah (terdengar: "$spoken"). Soal ini masuk ke slide Remedial.';
          }
        });
        // Jika suara sudah final & terdengar kata, langsung kunci & periksa otomatis (tidak bisa voice ulang di slide ini)
        if (matched || (result.finalResult && spoken.isNotEmpty)) {
          if (!_checked) _checkAnswer();
        }
      },
    );
  }

  List<SubExercise> _generateExercises() {
    if (widget.isArabic) {
      return _arabicExercises();
    }
    return _indonesianExercises();
  }

  List<SubExercise> _indonesianExercises() {
    final idx = (widget.levelId - 1) % 3;
    if (widget.isWriting) {
      final letters = [
        ['A', 'Tarik garis miring kiri, miring kanan, lalu garis tengah.'],
        ['B', 'Buat garis lurus ke bawah, lalu dua lengkungan ke kanan.'],
        ['C', 'Buat satu garis melengkung terbuka ke kanan seperti bulan sabit.'],
      ];
      final target = letters[idx];
      return [
        SubExercise(
          type: SubExerciseType.intro,
          prompt: 'Kenali bentuk huruf yang akan ditulis',
          mainSymbol: target[0],
          helperText: target[1],
        ),
        SubExercise(
          type: SubExerciseType.tracing,
          prompt: 'Tebalkan huruf "${target[0]}" di papan tulis',
          mainSymbol: target[0],
          helperText: 'Gunakan jari atau mouse untuk mengikuti garis huruf.',
        ),
        SubExercise(
          type: SubExerciseType.multipleChoice,
          prompt: 'Manakah huruf yang baru saja kamu tulis?',
          mainSymbol: '✏️',
          options: const ['A', 'B', 'C', 'D'],
          correctAnswer: target[0],
        ),
      ];
    }

    // Bahasa Indonesia - Membaca
    if (idx == 0) {
      return const [
        SubExercise(
          type: SubExerciseType.intro,
          prompt: 'Dengarkan lalu ucapkan huruf vokal ini',
          mainSymbol: 'A  I  U',
          helperText: 'Ucapkan dengan jelas: "A" seperti Apel, "I" seperti Ikan, "U" seperti Ular.',
          ttsText: 'A, I, U',
          expectedVoiceKeywords: ['a i u', 'aiu'],
          correctAnswer: 'A I U',
        ),
        SubExercise(
          type: SubExerciseType.multipleChoice,
          prompt: 'Huruf pertama untuk kata "🍎 Apel" adalah...',
          mainSymbol: '🍎',
          options: ['A', 'I', 'U', 'O'],
          correctAnswer: 'A',
        ),
        SubExercise(
          type: SubExerciseType.buildWord,
          prompt: 'Susun suku kata menjadi kata "BUKU"',
          mainSymbol: '📖',
          wordTiles: ['KU', 'BU', 'BA', 'BI'],
          correctAnswer: 'BUKU',
        ),
      ];
    } else if (idx == 1) {
      return const [
        SubExercise(
          type: SubExerciseType.intro,
          prompt: 'Dengarkan lalu ucapkan huruf konsonan ini',
          mainSymbol: 'B  C  D',
          helperText: 'Rapatkan bibir untuk "B", ucapkan "C" seperti Ceri, dan "D" seperti Dadu.',
          ttsText: 'B, C, D',
          expectedVoiceKeywords: ['b c d', 'bcd', 'be ce de'],
          correctAnswer: 'B C D',
        ),
        SubExercise(
          type: SubExerciseType.multipleChoice,
          prompt: 'Manakah suku kata awal untuk "⚽ Bola"?',
          mainSymbol: '⚽',
          options: ['BA', 'BI', 'BU', 'BO'],
          correctAnswer: 'BO',
        ),
        SubExercise(
          type: SubExerciseType.buildWord,
          prompt: 'Susun suku kata menjadi kata "BOLA"',
          mainSymbol: '⚽',
          wordTiles: ['LA', 'BO', 'LI', 'BA'],
          correctAnswer: 'BOLA',
        ),
      ];
    } else {
      return const [
        SubExercise(
          type: SubExerciseType.intro,
          prompt: 'Dengarkan lalu ucapkan kata ini',
          mainSymbol: 'BA - JU',
          helperText: 'Baca perlahan: BA... JU... menjadi BAJU!',
          ttsText: 'Ba, ju. Baju',
          expectedVoiceKeywords: ['baju', 'ba ju'],
          correctAnswer: 'BAJU',
        ),
        SubExercise(
          type: SubExerciseType.multipleChoice,
          prompt: 'Bacaan yang tepat untuk "👕 Baju" adalah...',
          mainSymbol: '👕',
          options: ['BA-JU', 'BU-KU', 'BO-LA', 'BA-TU'],
          correctAnswer: 'BA-JU',
        ),
        SubExercise(
          type: SubExerciseType.buildWord,
          prompt: 'Susun suku kata menjadi kata "BAJU"',
          mainSymbol: '👕',
          wordTiles: ['JU', 'BA', 'JA', 'BU'],
          correctAnswer: 'BAJU',
        ),
      ];
    }
  }

  List<SubExercise> _arabicExercises() {
    final idx = (widget.levelId - 1) % 3;
    if (widget.isWriting) {
      final letters = [
        ['ب', 'Tarik garis melengkung dari kanan ke kiri, lalu beri 1 titik di bawah.'],
        ['ت', 'Buat lengkungan dari kanan ke kiri, lalu beri 2 titik di atas.'],
        ['ث', 'Buat lengkungan dari kanan ke kiri, lalu beri 3 titik di atas.'],
      ];
      final target = letters[idx];
      return [
        SubExercise(
          type: SubExerciseType.intro,
          prompt: 'Kenali bentuk huruf Hijaiyah',
          mainSymbol: target[0],
          helperText: target[1],
        ),
        SubExercise(
          type: SubExerciseType.tracing,
          prompt: 'Tulis huruf "${target[0]}" dari kanan ke kiri',
          mainSymbol: target[0],
          helperText: 'Ikuti bentuk huruf dengan jari atau mouse.',
        ),
        SubExercise(
          type: SubExerciseType.multipleChoice,
          prompt: 'Manakah huruf Hijaiyah yang baru kamu tulis?',
          mainSymbol: '✏️',
          options: const ['ا', 'ب', 'ت', 'ث'],
          correctAnswer: target[0],
        ),
      ];
    }

    // Bahasa Arab - Membaca
    if (idx == 0) {
      return const [
        SubExercise(
          type: SubExerciseType.intro,
          prompt: 'Dengarkan lalu ucapkan huruf Hijaiyah ini',
          mainSymbol: 'ب',
          helperText: 'Ini huruf "BA" (1 titik di bawah). Rapatkan kedua bibir lembut lalu ucapkan "BA!".',
          ttsText: 'بَ',
          expectedVoiceKeywords: ['ba', 'bah', 'ب', 'با', 'باء'],
          correctAnswer: 'BA (ب)',
        ),
        SubExercise(
          type: SubExerciseType.multipleChoice,
          prompt: 'Manakah huruf Hijaiyah yang berbunyi "BA"?',
          mainSymbol: '🔊 "BA"',
          options: ['ا', 'ب', 'ت', 'ث'],
          correctAnswer: 'ب',
        ),
        SubExercise(
          type: SubExerciseType.buildWord,
          prompt: 'Susun bunyi huruf untuk kata "BA - TA"',
          mainSymbol: 'بَ تَ',
          wordTiles: ['TA (تَ)', 'BA (بَ)', 'TSA (ثَ)'],
          correctAnswer: 'BA (بَ)TA (تَ)',
        ),
      ];
    } else if (idx == 1) {
      return const [
        SubExercise(
          type: SubExerciseType.intro,
          prompt: 'Dengarkan lalu ucapkan huruf Hijaiyah Ta',
          mainSymbol: 'ت',
          helperText: 'Ini huruf "TA" (2 titik di atas). Ujung lidah menyentuh pangkal gigi atas.',
          ttsText: 'تَ',
          expectedVoiceKeywords: ['ta', 'tah', 'ت', 'تا', 'تاء'],
          correctAnswer: 'TA (ت)',
        ),
        SubExercise(
          type: SubExerciseType.multipleChoice,
          prompt: 'Huruf "ت" memiliki bunyi...',
          mainSymbol: 'ت',
          options: ['ALIF', 'BA', 'TA', 'TSA'],
          correctAnswer: 'TA',
        ),
        SubExercise(
          type: SubExerciseType.buildWord,
          prompt: 'Susun bunyi huruf untuk "TA - BA"',
          mainSymbol: 'تَ بَ',
          wordTiles: ['BA (بَ)', 'TA (تَ)', 'JA (جَ)'],
          correctAnswer: 'TA (تَ)BA (بَ)',
        ),
      ];
    } else {
      return const [
        SubExercise(
          type: SubExerciseType.intro,
          prompt: 'Dengarkan lalu ucapkan huruf Hijaiyah Tsa',
          mainSymbol: 'ث',
          helperText: 'Ini huruf "TSA" (3 titik di atas). Ujung lidah sedikit keluar di antara gigi.',
          ttsText: 'ثَ',
          expectedVoiceKeywords: ['tsa', 'sa', 'ث', 'ثا', 'ثاء'],
          correctAnswer: 'TSA (ث)',
        ),
        SubExercise(
          type: SubExerciseType.multipleChoice,
          prompt: 'Manakah huruf yang memiliki 3 titik di atas?',
          mainSymbol: '🔊 "TSA"',
          options: ['ب', 'ت', 'ث', 'ج'],
          correctAnswer: 'ث',
        ),
        SubExercise(
          type: SubExerciseType.buildWord,
          prompt: 'Susun bunyi huruf untuk "TSA - BA"',
          mainSymbol: 'ثَ بَ',
          wordTiles: ['BA (بَ)', 'TSA (ثَ)', 'TA (تَ)'],
          correctAnswer: 'TSA (ثَ)BA (بَ)',
        ),
      ];
    }
  }

  bool get _canCheck {
    final ex = _exercises[_currentIndex];
    switch (ex.type) {
      case SubExerciseType.intro:
        if (!widget.isWriting && ex.expectedVoiceKeywords.isNotEmpty) {
          return _hasSpokenAttempt;
        }
        return true;
      case SubExerciseType.multipleChoice:
        return _selectedOption != null;
      case SubExerciseType.buildWord:
        return _builtTiles.isNotEmpty;
      case SubExerciseType.tracing:
        return _strokePoints.length > 8;
    }
  }

  void _checkAnswer() {
    final ex = _exercises[_currentIndex];
    bool correct = true;

    if (ex.type == SubExerciseType.intro &&
        !widget.isWriting &&
        ex.expectedVoiceKeywords.isNotEmpty) {
      correct = _voiceMatched;
    } else if (ex.type == SubExerciseType.multipleChoice) {
      correct = _selectedOption == ex.correctAnswer;
    } else if (ex.type == SubExerciseType.buildWord) {
      correct = _builtTiles.join('') == ex.correctAnswer;
    } else {
      correct = true;
    }

    setState(() {
      _checked = true;
      _isCorrect = correct;
      if (correct) {
        _solvedCount++;
        if (!ex.isRemedial) _correctCount++;
      } else {
        // Masukkan ke antrean remedial di slide terakhir agar wajib diulang sampai benar!
        _exercises.add(ex.asRemedial());
      }
    });
  }

  void _continueNext() {
    if (_currentIndex < _exercises.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _builtTiles.clear();
        _strokePoints.clear();
        _checked = false;
        _isCorrect = false;
        _voiceMatched = false;
        _hasSpokenAttempt = false;
        _recognizedText = '';
        _voiceFeedback = null;
      });
    } else {
      // Selesai semua sub-latihan (termasuk remedial) -> catat progres asli ke AppState & Firestore!
      final streakUpdated = appState.completeLetter();
      _showCompletionDialog(streakUpdated: streakUpdated);
    }
  }

  void _showCompletionDialog({required bool streakUpdated}) {
    final accuracy = ((_correctCount / _initialExerciseCount) * 100).round().clamp(0, 100);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Column(
          children: [
            Icon(Icons.emoji_events_rounded, color: Color(0xFFFFB300), size: 58),
            SizedBox(height: 8),
            Text(
              'Pelajaran Selesai! 🎉',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Hebat! Kamu telah menyelesaikan "${widget.levelTitle}".',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildResultChip('Bintang', '+10 ⭐', const Color(0xFFFFF3E0), const Color(0xFFE65100)),
                _buildResultChip('Akurasi', '$accuracy%', const Color(0xFFE8F5E9), const Color(0xFF00C853)),
              ],
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                if (streakUpdated) {
                  _showStreakCelebration();
                } else {
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text(
                'LANJUTKAN',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showStreakCelebration() {
    final streak = appState.currentStreak;
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    // Mulai tampilan 7 hari dari hari awal rentetan (maks 6 hari sebelum hari ini)
    final daysBack = (streak - 1).clamp(0, 6);
    final startDate = todayDate.subtract(Duration(days: daysBack));
    const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.3, end: 1.0),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          colors: [Color(0xFFFFE082), Color(0xFFFF6D00)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF6D00).withValues(alpha: 0.45),
                            blurRadius: 24,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.local_fire_department_rounded,
                        color: Colors.white,
                        size: 68,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              Text(
                '$streak Hari Rentetan!',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6D00),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                streak == 1
                    ? 'Api Belajarmu resmi menyala hari ini! Teruskan belajar setiap hari agar apinya tidak padam.'
                    : 'Keren! Kamu berhasil melanjutkan rentetan belajarmu hari ini!',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.4),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (i) {
                  final date = startDate.add(Duration(days: i));
                  final isToday = date == todayDate;
                  final isActive = !date.isAfter(todayDate);
                  final label = dayNames[date.weekday - 1];
                  return Column(
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                          color: isToday ? const Color(0xFFFF6D00) : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: isActive ? const Color(0xFFFF8C00) : const Color(0xFFEDEFF5),
                          shape: BoxShape.circle,
                          border: isToday
                              ? Border.all(color: const Color(0xFFFF6D00), width: 2)
                              : null,
                        ),
                        child: Icon(
                          isActive ? Icons.check_rounded : Icons.circle,
                          color: isActive ? Colors.white : Colors.transparent,
                          size: 16,
                        ),
                      ),
                    ],
                  );
                }),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8C00),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'TERUSKAN API BELAJAR! 🔥',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultChip(String label, String value, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: fg)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: fg)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ex = _exercises[_currentIndex];
    final progress = (_solvedCount / _initialExerciseCount).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: Column(
          children: [
            // Top Duolingo-style Progress Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.grey, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 14,
                        backgroundColor: const Color(0xFFE0E4EC),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00C853)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$_solvedCount/$_initialExerciseCount',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                ],
              ),
            ),

            // Main Sub-Exercise Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          widget.levelTitle,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF9C4DFF),
                            letterSpacing: 0.6,
                          ),
                        ),
                        if (ex.isRemedial) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'REMEDIAL 🔄',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ex.prompt,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildExerciseBody(ex),
                  ],
                ),
              ),
            ),

            // Bottom Feedback & Action Button
            _buildBottomBar(ex),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseBody(SubExercise ex) {
    switch (ex.type) {
      case SubExerciseType.intro:
        final requiresVoice = !widget.isWriting && ex.expectedVoiceKeywords.isNotEmpty;
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                ex.mainSymbol,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF8C00),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                ex.helperText,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
              ),
              if (requiresVoice) ...[
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _speak(ex.ttsText),
                      icon: Icon(
                        _isSpeaking ? Icons.graphic_eq : Icons.volume_up_rounded,
                        color: Colors.white,
                      ),
                      label: Text(
                        _isSpeaking ? 'Memutar...' : 'Dengarkan',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E88E5),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _checked ? null : () => _toggleListen(ex),
                      icon: Icon(
                        _isListening ? Icons.stop_circle : Icons.mic_rounded,
                        color: Colors.white,
                      ),
                      label: Text(
                        _isListening ? 'Berhenti' : 'Ucapkan 🎤',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _voiceMatched
                            ? const Color(0xFF00C853)
                            : (_isListening ? Colors.red : const Color(0xFFFF8C00)),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ],
                ),
                if (_recognizedText.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Terdengar: "$_recognizedText"',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3142),
                    ),
                  ),
                ],
                if (_voiceFeedback != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: _voiceMatched
                          ? const Color(0xFFE8F5E9)
                          : (_isListening ? const Color(0xFFFFF3E0) : const Color(0xFFFFEBEE)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _voiceFeedback!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _voiceMatched
                            ? const Color(0xFF1B5E20)
                            : (_isListening ? const Color(0xFFE65100) : Colors.red.shade800),
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Wajib ucapkan huruf dengan benar lewat mikrofon untuk lanjut.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ],
            ],
          ),
        );

      case SubExerciseType.multipleChoice:
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                ex.mainSymbol,
                style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 22),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.7,
              children: ex.options.map((opt) {
                final selected = _selectedOption == opt;
                return Material(
                  color: selected ? const Color(0xFFE3F2FD) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    mouseCursor: SystemMouseCursors.click,
                    onTap: _checked ? null : () => setState(() => _selectedOption = opt),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected ? const Color(0xFF1E88E5) : Colors.grey.shade300,
                          width: selected ? 2.5 : 1.5,
                        ),
                      ),
                      child: Text(
                        opt,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: selected ? const Color(0xFF1565C0) : const Color(0xFF2D3142),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case SubExerciseType.buildWord:
        return Column(
          children: [
            Text(ex.mainSymbol, style: const TextStyle(fontSize: 52)),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 68),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
              ),
              child: _builtTiles.isEmpty
                  ? const Center(
                      child: Text(
                        'Ketuk potongan kata di bawah untuk menyusun',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: _builtTiles.asMap().entries.map((entry) {
                        return ActionChip(
                          label: Text(
                            entry.value,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          backgroundColor: const Color(0xFFFFF3E0),
                          onPressed: _checked
                              ? null
                              : () => setState(() => _builtTiles.removeAt(entry.key)),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: ex.wordTiles.map((tile) {
                final used = _builtTiles.contains(tile);
                return ActionChip(
                  label: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      tile,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: used ? Colors.grey : const Color(0xFF2D3142),
                      ),
                    ),
                  ),
                  backgroundColor: used ? Colors.grey.shade200 : Colors.white,
                  side: BorderSide(color: Colors.grey.shade300),
                  onPressed: (_checked || used)
                      ? null
                      : () => setState(() => _builtTiles.add(tile)),
                );
              }).toList(),
            ),
          ],
        );

      case SubExerciseType.tracing:
        return Column(
          children: [
            Container(
              height: 260,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFFFCC80), width: 2),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    ex.mainSymbol,
                    style: TextStyle(
                      fontSize: 150,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.withValues(alpha: 0.2),
                    ),
                  ),
                  GestureDetector(
                    onPanUpdate: _checked
                        ? null
                        : (details) {
                            setState(() {
                              _strokePoints.add(details.localPosition);
                            });
                          },
                    onPanEnd: _checked
                        ? null
                        : (_) => setState(() => _strokePoints.add(null)),
                    child: CustomPaint(
                      painter: _TracingPainter(_strokePoints),
                      size: Size.infinite,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(ex.helperText, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                TextButton.icon(
                  onPressed: _checked ? null : () => setState(() => _strokePoints.clear()),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Hapus'),
                ),
              ],
            ),
          ],
        );
    }
  }

  Widget _buildBottomBar(SubExercise ex) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: BoxDecoration(
        color: _checked
            ? (_isCorrect ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE))
            : Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_checked) ...[
            Row(
              children: [
                Icon(
                  _isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: _isCorrect ? const Color(0xFF00C853) : Colors.red,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _isCorrect
                        ? 'Hebat! Jawabanmu benar! 🌟'
                        : 'Salah! Jawaban benar: ${ex.correctAnswer}. Soal ini akan diulang di slide Remedial.',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: _isCorrect ? const Color(0xFF1B5E20) : Colors.red.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          ElevatedButton(
            onPressed: _checked
                ? _continueNext
                : (_canCheck ? _checkAnswer : null),
            style: ElevatedButton.styleFrom(
              backgroundColor: _checked
                  ? (_isCorrect ? const Color(0xFF00C853) : Colors.red)
                  : const Color(0xFF00C853),
              disabledBackgroundColor: Colors.grey.shade300,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: Text(
              _checked
                  ? (_currentIndex == _exercises.length - 1 ? 'SELESAI' : 'LANJUTKAN')
                  : (ex.type == SubExerciseType.intro && (widget.isWriting || ex.expectedVoiceKeywords.isEmpty)
                      ? 'MENGERTI, LANJUT'
                      : 'PERIKSA'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TracingPainter extends CustomPainter {
  final List<Offset?> points;
  _TracingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFF8C00)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 10.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TracingPainter oldDelegate) => true;
}
