import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../services/app_state.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  // Mode 0: Flashcard Huruf, Mode 1: Papan Tulis Bebas, Mode 2: Huruf & Bunyi
  int _selectedMode = 0;

  // Flashcard state
  int _cardIndex = 0;
  bool _showWordSide = false;

  // Freehand canvas state
  final List<Offset?> _points = [];
  Color _brushColor = const Color(0xFFFF8C00);
  int _guideIndex = 0;

  // Huruf & Bunyi (TTS) state
  final FlutterTts _tts = FlutterTts();
  int? _playingSoundIndex;

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _playLetterSound(int index, String text, bool isArabic) async {
    setState(() => _playingSoundIndex = index);
    try {
      await _tts.stop();
      await _tts.setLanguage(isArabic ? 'ar-SA' : 'id-ID');
      await _tts.setSpeechRate(kIsWeb ? 0.72 : 0.42);
      await _tts.setVolume(1.0);
      await _tts.speak(text);
    } catch (_) {
      // ignore
    }
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _playingSoundIndex == index) {
        setState(() => _playingSoundIndex = null);
      }
    });
  }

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

  static const _soundsId = [
    {'symbol': 'Aa', 'name': 'Huruf A', 'tts': 'A. Apel', 'tip': 'Buka mulut lebar: "A!"'},
    {'symbol': 'Bb', 'name': 'Huruf B', 'tts': 'B. Buku', 'tip': 'Rapatkan bibir lalu bunyikan: "B!"'},
    {'symbol': 'Cc', 'name': 'Huruf C', 'tts': 'C. Ceri', 'tip': 'Ucapkan lembut: "C!"'},
    {'symbol': 'Dd', 'name': 'Huruf D', 'tts': 'D. Dadu', 'tip': 'Ujung lidah ke langit mulut: "D!"'},
    {'symbol': 'Ee', 'name': 'Huruf E', 'tts': 'E. Elang', 'tip': 'Senyum ringan lalu bunyikan: "E!"'},
  ];

  static const _soundsAr = [
    {'symbol': 'ا', 'name': 'Alif', 'tts': 'أَ', 'tip': 'Bunyi jelas dari tenggorokan: "A!"'},
    {'symbol': 'ب', 'name': 'Ba', 'tts': 'بَ', 'tip': '1 titik di bawah, rapatkan bibir: "BA!"'},
    {'symbol': 'ت', 'name': 'Ta', 'tts': 'تَ', 'tip': '2 titik di atas, ujung lidah ke gigi: "TA!"'},
    {'symbol': 'ث', 'name': 'Tsa', 'tts': 'ثَ', 'tip': '3 titik di atas, lidah di antara gigi: "TSA!"'},
    {'symbol': 'ج', 'name': 'Jim', 'tts': 'جَ', 'tip': '1 titik di tengah: "JA!"'},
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
                      _buildModeTab(2, 'Huruf & Bunyi', Icons.volume_up_rounded, const Color(0xFF9C4DFF)),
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
                            : _buildLetterSoundsView(isArabic, unlockedCount),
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
        if (cards.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (safeIndex > 0)
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _cardIndex = safeIndex - 1;
                      _showWordSide = false;
                    });
                  },
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Sebelum', style: TextStyle(fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                )
              else
                const SizedBox(width: 96),
              Text(
                '${safeIndex + 1} / ${cards.length}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
              ),
              if (safeIndex < cards.length - 1)
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _cardIndex = safeIndex + 1;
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
                )
              else
                const SizedBox(width: 96),
            ],
          )
        else
          const Text(
            '1 / 1 • Selesaikan level di Home untuk membuka kartu berikutnya',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey),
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

  Widget _buildLetterSoundsView(bool isArabic, int unlockedCount) {
    final items = isArabic ? _soundsAr : _soundsId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ketuk huruf yang terbuka untuk mendengarkan bunyi & pelafalannya:',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 14),
        ...List.generate(items.length, (i) {
          final item = items[i];
          final isLocked = i >= unlockedCount;
          final isPlaying = _playingSoundIndex == i;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: isLocked ? const Color(0xFFF1F3F6) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                mouseCursor: SystemMouseCursors.click,
                onTap: () {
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
                  _playLetterSound(i, item['tts']!, isArabic);
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isPlaying
                          ? const Color(0xFF9C4DFF)
                          : Colors.grey.shade200,
                      width: isPlaying ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isLocked
                              ? Colors.grey.shade300
                              : const Color(0xFFF3E5F5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          item['symbol']!,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: isLocked
                                ? Colors.grey.shade600
                                : const Color(0xFF7B1FA2),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name']!,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: isLocked ? Colors.grey : const Color(0xFF2D3142),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              isLocked
                                  ? 'Terkunci • Selesaikan level di Home'
                                  : item['tip']!,
                              style: TextStyle(
                                fontSize: 12,
                                color: isLocked ? Colors.grey : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isLocked
                            ? Icons.lock_rounded
                            : (isPlaying ? Icons.graphic_eq : Icons.volume_up_rounded),
                        color: isLocked
                            ? Colors.grey
                            : const Color(0xFF9C4DFF),
                        size: 26,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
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
