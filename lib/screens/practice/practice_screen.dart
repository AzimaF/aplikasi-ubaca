import 'package:flutter/material.dart';
import '../../services/app_state.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  // Mode 0: Flashcard Huruf, Mode 1: Papan Tulis Bebas, Mode 2: Kuis Kilat
  int _selectedMode = 0;

  // Flashcard state
  int _cardIndex = 0;
  bool _showWordSide = false;

  // Freehand canvas state
  final List<Offset?> _points = [];
  Color _brushColor = const Color(0xFFFF8C00);
  int _guideIndex = 0;

  // Quick Quiz state
  int _quizIndex = 0;
  int _quizScore = 0;
  String? _quizFeedback;

  static const _cardsId = [
    {'symbol': 'Aa', 'sound': 'A — Apel', 'emoji': '🍎', 'word': 'A-pel'},
    {'symbol': 'Bb', 'sound': 'B — Buku', 'emoji': '📖', 'word': 'Bu-ku'},
    {'symbol': 'Cc', 'sound': 'C — Ceri', 'emoji': '🍒', 'word': 'Ce-ri'},
    {'symbol': 'Dd', 'sound': 'D — Dadu', 'emoji': '🎲', 'word': 'Da-du'},
    {'symbol': 'Ee', 'sound': 'E — Elang', 'emoji': '🦅', 'word': 'E-lang'},
  ];

  static const _cardsAr = [
    {'symbol': 'ا', 'sound': 'Alif — Asadun (Singa)', 'emoji': '🦁', 'word': 'أَسَدٌ'},
    {'symbol': 'ب', 'sound': 'Ba — Baitun (Rumah)', 'emoji': '🏠', 'word': 'بَيْتٌ'},
    {'symbol': 'ت', 'sound': 'Ta — Tamrun (Kurma)', 'emoji': '🌴', 'word': 'تَمْرٌ'},
    {'symbol': 'ث', 'sound': 'Tsa — Tsaubun (Baju)', 'emoji': '👕', 'word': 'ثَوْبٌ'},
    {'symbol': 'ج', 'sound': 'Jim — Jamalun (Unta)', 'emoji': '🐪', 'word': 'جَمَلٌ'},
  ];

  static const _quizId = [
    {'q': 'Huruf awal untuk gambar 🍎 (Apel)?', 'opts': ['A', 'B', 'C', 'D'], 'ans': 'A'},
    {'q': 'Suku kata untuk 📖 (Buku)?', 'opts': ['BA-JU', 'BU-KU', 'BO-LA', 'BI-RU'], 'ans': 'BU-KU'},
    {'q': 'Huruf awal untuk 🎲 (Dadu)?', 'opts': ['B', 'C', 'D', 'E'], 'ans': 'D'},
  ];

  static const _quizAr = [
    {'q': 'Manakah huruf "Ba" (1 titik di bawah)?', 'opts': ['ا', 'ب', 'ت', 'ث'], 'ans': 'ب'},
    {'q': 'Manakah huruf "Ta" (2 titik di atas)?', 'opts': ['ب', 'ت', 'ث', 'ج'], 'ans': 'ت'},
    {'q': 'Manakah huruf "Tsa" (3 titik di atas)?', 'opts': ['ا', 'ت', 'ث', 'ح'], 'ans': 'ث'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isArabic = appState.selectedLanguage == 'ar';
        final totalCards = isArabic ? _cardsAr.length : _cardsId.length;
        final unlockedCount = (appState.completedLetters + 1).clamp(1, totalCards);
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FE),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Zona Latihan Mandiri',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3142),
                            ),
                          ),
                          Text(
                            'Terbuka $unlockedCount / $totalCards materi sesuai Level di Home',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          isArabic ? '🇸🇦 Arab' : '🇮🇩 Indonesia',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),

                // 3 Mode Latihan Mandiri (berbeda dengan peta level di Home)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    children: [
                      _buildModeTab(0, 'Flashcard', Icons.style_rounded, const Color(0xFF1E88E5)),
                      const SizedBox(width: 8),
                      _buildModeTab(1, 'Papan Tulis', Icons.brush_rounded, const Color(0xFFFF8C00)),
                      const SizedBox(width: 8),
                      _buildModeTab(2, 'Kuis Kilat', Icons.bolt_rounded, const Color(0xFF9C4DFF)),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: _selectedMode == 0
                        ? _buildFlashcardView(isArabic, unlockedCount)
                        : _selectedMode == 1
                            ? _buildFreeCanvasView(isArabic, unlockedCount)
                            : _buildQuickQuizView(isArabic, unlockedCount),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModeTab(int index, String label, IconData icon, Color color) {
    final selected = _selectedMode == index;
    return Expanded(
      child: Material(
        color: selected ? color : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          mouseCursor: SystemMouseCursors.click,
          onTap: () => setState(() => _selectedMode = index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 17, color: selected ? Colors.white : Colors.grey.shade700),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: selected ? Colors.white : Colors.grey.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFlashcardView(bool isArabic, int unlockedCount) {
    final allCards = isArabic ? _cardsAr : _cardsId;
    final cards = allCards.take(unlockedCount).toList();
    final safeIndex = _cardIndex % cards.length;
    final card = cards[safeIndex];

    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(28),
          mouseCursor: SystemMouseCursors.click,
          onTap: () => setState(() => _showWordSide = !_showWordSide),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 24),
            decoration: BoxDecoration(
              color: _showWordSide ? const Color(0xFFE3F2FD) : Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _showWordSide ? const Color(0xFF1E88E5) : Colors.grey.shade200,
                width: 2,
              ),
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
                  _showWordSide ? card['emoji']! : card['symbol']!,
                  style: TextStyle(
                    fontSize: _showWordSide ? 68 : 88,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E88E5),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _showWordSide ? card['word']! : card['sound']!,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _showWordSide ? 'Ketuk untuk kembali ke huruf' : 'Ketuk kartu untuk melihat contoh kata',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _cardIndex = (_cardIndex - 1 + cards.length) % cards.length;
                  _showWordSide = false;
                });
              },
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Sebelum', style: TextStyle(fontSize: 13)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            Text(
              '${safeIndex + 1} / ${cards.length}',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
            ),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _cardIndex = (_cardIndex + 1) % cards.length;
                  _showWordSide = false;
                });
              },
              icon: const Text('Berikut', style: TextStyle(color: Colors.white, fontSize: 13)),
              label: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFreeCanvasView(bool isArabic, int unlockedCount) {
    final guides = isArabic ? ['ا', 'ب', 'ت', 'ث', 'ج', 'ح'] : ['A', 'B', 'C', 'D', 'E', 'F'];
    final safeGuide = (_guideIndex % unlockedCount).clamp(0, unlockedCount - 1);
    final currentGuide = guides[safeGuide];
    const colors = [
      Color(0xFFFF8C00),
      Color(0xFF1E88E5),
      Color(0xFF00C853),
      Color(0xFF9C4DFF),
    ];

    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: guides.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final isLocked = i >= unlockedCount;
              final active = i == safeGuide;
              return ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLocked) ...[
                      const Icon(Icons.lock_rounded, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      guides[i],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isLocked
                            ? Colors.grey
                            : (active ? Colors.white : const Color(0xFF2D3142)),
                      ),
                    ),
                  ],
                ),
                selected: active,
                selectedColor: const Color(0xFFFF8C00),
                onSelected: (_) {
                  if (isLocked) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Selesaikan level sebelumnya di Home untuk membuka huruf ini! 🔒'),
                        backgroundColor: Colors.orange,
                        duration: Duration(seconds: 2),
                      ),
                    );
                    return;
                  }
                  setState(() {
                    _guideIndex = i;
                    _points.clear();
                  });
                },
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Container(
          height: 270,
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
                currentGuide,
                style: TextStyle(
                  fontSize: 150,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.withValues(alpha: 0.18),
                ),
              ),
              GestureDetector(
                onPanUpdate: (d) => setState(() => _points.add(d.localPosition)),
                onPanEnd: (_) => setState(() => _points.add(null)),
                child: CustomPaint(
                  painter: _FreeDrawPainter(_points, _brushColor),
                  size: Size.infinite,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: colors.map((c) {
                final selected = _brushColor == c;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setState(() => _brushColor = c),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: selected ? Border.all(color: Colors.black87, width: 2.5) : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _points.clear()),
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              label: const Text('Bersihkan', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickQuizView(bool isArabic, int unlockedCount) {
    final allQuestions = isArabic ? _quizAr : _quizId;
    final questions = allQuestions.take(unlockedCount.clamp(1, allQuestions.length)).toList();
    final item = questions[_quizIndex % questions.length];
    final opts = item['opts'] as List<String>;
    final ans = item['ans'] as String;

    return Container(
      padding: const EdgeInsets.all(22),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TANTANGAN KILAT ⚡',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Color(0xFF9C4DFF),
                ),
              ),
              Text(
                'Skor: $_quizScore',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF8C00)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item['q'] as String,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3142),
            ),
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.1,
            children: opts.map((opt) {
              return ElevatedButton(
                onPressed: () {
                  final ok = opt == ans;
                  setState(() {
                    if (ok) {
                      _quizScore++;
                      appState.addStars(5);
                      _quizFeedback = 'Benar! +5 ⭐';
                    } else {
                      _quizFeedback = 'Kurang tepat, jawabannya "$ans".';
                    }
                    _quizIndex = (_quizIndex + 1) % questions.length;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5F7FA),
                  foregroundColor: const Color(0xFF2D3142),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: Text(
                  opt,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              );
            }).toList(),
          ),
          if (_quizFeedback != null) ...[
            const SizedBox(height: 16),
            Text(
              _quizFeedback!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _quizFeedback!.startsWith('Benar')
                    ? const Color(0xFF00C853)
                    : Colors.red,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FreeDrawPainter extends CustomPainter {
  final List<Offset?> points;
  final Color color;
  _FreeDrawPainter(this.points, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 9.0;
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FreeDrawPainter oldDelegate) => true;
}
