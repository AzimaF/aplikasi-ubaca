import 'package:flutter/material.dart';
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

  const SubExercise({
    required this.type,
    required this.prompt,
    required this.mainSymbol,
    this.helperText = '',
    this.options = const [],
    this.correctAnswer = '',
    this.wordTiles = const [],
  });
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
  int _currentIndex = 0;
  int _correctCount = 0;

  // Interactive states
  String? _selectedOption;
  final List<String> _builtTiles = [];
  final List<Offset?> _strokePoints = [];
  bool _checked = false;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _exercises = _generateExercises();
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
          prompt: 'Kenali huruf vokal & bunyinya',
          mainSymbol: 'A  I  U',
          helperText: 'Ucapkan dengan jelas: "A" seperti Apel, "I" seperti Ikan, "U" seperti Ular.',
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
          prompt: 'Kenali huruf konsonan dasar',
          mainSymbol: 'B  C  D',
          helperText: 'Rapatkan bibir untuk "B", ucapkan "C" seperti Ceri, dan "D" seperti Dadu.',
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
          prompt: 'Gabungkan suku kata menjadi kata utuh',
          mainSymbol: 'BA - JU',
          helperText: 'Baca perlahan: BA... JU... menjadi BAJU!',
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
          prompt: 'Kenali huruf Hijaiyah & makhrajnya',
          mainSymbol: 'ب',
          helperText: 'Ini huruf "BA" (1 titik di bawah). Rapatkan kedua bibir lembut lalu ucapkan "BA!".',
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
          prompt: 'Kenali huruf Hijaiyah Ta',
          mainSymbol: 'ت',
          helperText: 'Ini huruf "TA" (2 titik di atas). Ujung lidah menyentuh pangkal gigi atas.',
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
          prompt: 'Kenali huruf Hijaiyah Tsa',
          mainSymbol: 'ث',
          helperText: 'Ini huruf "TSA" (3 titik di atas). Ujung lidah sedikit keluar di antara gigi.',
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

    if (ex.type == SubExerciseType.multipleChoice) {
      correct = _selectedOption == ex.correctAnswer;
    } else if (ex.type == SubExerciseType.buildWord) {
      correct = _builtTiles.join('') == ex.correctAnswer;
    } else {
      correct = true;
    }

    setState(() {
      _checked = true;
      _isCorrect = correct;
      if (correct) _correctCount++;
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
      });
    } else {
      // Selesai semua sub-latihan -> catat progres asli ke AppState & Firestore!
      final streakUpdated = appState.completeLetter();
      _showCompletionDialog(streakUpdated: streakUpdated);
    }
  }

  void _showCompletionDialog({required bool streakUpdated}) {
    final accuracy = ((_correctCount / _exercises.length) * 100).round();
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
    final todayWeekday = DateTime.now().weekday; // 1=Sen .. 7=Min
    const dayLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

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
                  final dayNum = i + 1;
                  final isToday = dayNum == todayWeekday;
                  final isActive = dayNum <= todayWeekday && dayNum > todayWeekday - streak;
                  return Column(
                    children: [
                      Text(
                        dayLabels[i],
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
    final progress = (_currentIndex + (_checked ? 1 : 0)) / _exercises.length;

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
                    '${_currentIndex + 1}/${_exercises.length}',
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
                    Text(
                      widget.levelTitle,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF9C4DFF),
                        letterSpacing: 0.6,
                      ),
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
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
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
              const SizedBox(height: 18),
              Text(
                ex.helperText,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.5),
              ),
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
                        : 'Kurang tepat. Jawaban benar: ${ex.correctAnswer}',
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
                  : (ex.type == SubExerciseType.intro ? 'MENGERTI, LANJUT' : 'PERIKSA'),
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
