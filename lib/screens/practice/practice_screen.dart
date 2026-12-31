import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../data/curriculum_data.dart';
import '../../services/app_state.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

enum _CanvasTool { scroll, pencil, eraser }

class _DrawnStroke {
  final List<Offset> points;
  final Color color;
  final double width;
  final bool isEraser;
  _DrawnStroke({
    required this.points,
    required this.color,
    required this.width,
    this.isEraser = false,
  });
}

class _PracticeScreenState extends State<PracticeScreen> {
  // Mode 0: Flashcard Huruf, Mode 1: Papan Tulis Bebas, Mode 2: Huruf & Bunyi
  int _selectedMode = 0;

  // Flashcard state
  int _cardIndex = 0;
  bool _showWordSide = false;

  // Freehand canvas state
  final List<_DrawnStroke> _strokes = [];
  Color _brushColor = const Color(0xFFFF8C00);
  _CanvasTool _activeTool = _CanvasTool.scroll;
  bool _drawAnimalMode = false;
  int _guideIndex = 0;

  // Huruf & Bunyi (TTS + STT) state
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();
  int? _playingSoundIndex;
  int? _listeningIndex;
  String? _practiceVoiceResult;
  bool _practiceVoiceCorrect = false;

  @override
  void dispose() {
    _tts.stop();
    _stt.stop();
    super.dispose();
  }

  Future<void> _practiceSpeak(int index, LevelData item) async {
    if (_listeningIndex == index) {
      await _stt.stop();
      if (mounted) setState(() => _listeningIndex = null);
      return;
    }

    final available = await _stt.initialize(
      onStatus: (status) {
        if ((status == 'done' || status == 'notListening') && mounted) {
          setState(() => _listeningIndex = null);
        }
      },
      onError: (_) {
        if (mounted) {
          setState(() {
            _listeningIndex = null;
            _practiceVoiceCorrect = false;
            _practiceVoiceResult = 'Mikrofon tidak menangkap suara. Coba ucapkan lagi.';
          });
        }
      },
    );

    if (!available) {
      if (mounted) {
        setState(() {
          _listeningIndex = null;
          _practiceVoiceCorrect = false;
          _practiceVoiceResult = 'Izinkan akses mikrofon terlebih dahulu.';
        });
      }
      return;
    }

    setState(() {
      _listeningIndex = index;
      _practiceVoiceCorrect = false;
      _practiceVoiceResult = 'Mendengarkan "${item.title}"... 🎤';
    });

    await _stt.listen(
      listenOptions: SpeechListenOptions(listenMode: ListenMode.confirmation),
      onResult: (result) {
        final spoken = result.recognizedWords.trim();
        if (!mounted) return;
        final norm = spoken
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF\s]'), '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        final compact = norm.replaceAll(' ', '');
        final matched = item.voiceKeywords.any((kw) {
          final k = kw.toLowerCase().trim();
          return norm == k || compact == k.replaceAll(' ', '');
        });

        setState(() {
          if (matched) {
            _practiceVoiceCorrect = true;
            _listeningIndex = null;
            _practiceVoiceResult = 'Benar! Pelafalan "$spoken" tepat! 🎉';
            _stt.stop();
          } else if (result.finalResult) {
            _practiceVoiceCorrect = false;
            _listeningIndex = null;
            _practiceVoiceResult = spoken.isEmpty
                ? 'Suara belum terdengar. Coba lagi!'
                : 'Belum sesuai (terdengar: "$spoken"). Coba ucapkan "${item.symbol}" lagi!';
          }
        });
      },
    );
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isArabic = appState.selectedLanguage == 'ar';
        final allLevels = CurriculumData.getUnits(isArabic)
            .expand((u) => u.levels)
            .toList();
        final totalCards = allLevels.length;
        final unlockedCount = appState.isDeveloperAccount
            ? totalCards
            : (appState.completedLetters + 1).clamp(1, totalCards);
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Zona Latihan Mandiri',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2D3142),
                              ),
                            ),
                            Text(
                              'Terbuka $unlockedCount / $totalCards materi sesuai Level di Home',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          isArabic ? '🇸🇦 AR' : '🇮🇩 ID',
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
                        ? _buildFlashcardView(allLevels, unlockedCount)
                        : _selectedMode == 1
                            ? _buildFreeCanvasView(allLevels, unlockedCount)
                            : _buildLetterSoundsView(allLevels, isArabic, unlockedCount),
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

  Widget _buildFlashcardView(List<LevelData> allLevels, int unlockedCount) {
    final cards = allLevels.take(unlockedCount).toList();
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
                  _showWordSide ? card.wordEmoji : card.symbol,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: _showWordSide ? 64 : 52,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E88E5),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _showWordSide ? card.wordAnswer : card.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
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

  Widget _buildFreeCanvasView(List<LevelData> allLevels, int unlockedCount) {
    final guides = allLevels
        .map((e) => _drawAnimalMode ? '${e.wordEmoji} ${e.title}' : e.symbol)
        .toList();
    final safeGuide = (_guideIndex % unlockedCount).clamp(0, unlockedCount - 1);
    final currentLevel = allLevels[safeGuide];
    final currentGuide = _drawAnimalMode ? currentLevel.wordEmoji : currentLevel.symbol;
    const colors = [
      Color(0xFFE53935), // Merah
      Color(0xFFFF8C00), // Oranye
      Color(0xFFFDD835), // Kuning
      Color(0xFF00C853), // Hijau
      Color(0xFF1E88E5), // Biru
      Color(0xFF9C4DFF), // Ungu
      Color(0xFFEC407A), // Pink
      Color(0xFF2D3142), // Hitam
    ];
    final canDraw = _activeTool == _CanvasTool.pencil || _activeTool == _CanvasTool.eraser;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pilihan Mode Panduan: Huruf vs Gambar Hewan/Benda (sesuai level terbuka di Home)
        Row(
          children: [
            Expanded(
              child: _buildToolButton(
                icon: Icons.abc_rounded,
                label: 'Tulis Huruf',
                active: !_drawAnimalMode,
                activeColor: const Color(0xFFFF8C00),
                onTap: () => setState(() {
                  _drawAnimalMode = false;
                  _strokes.clear();
                }),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildToolButton(
                icon: Icons.pets_rounded,
                label: 'Gambar Hewan',
                active: _drawAnimalMode,
                activeColor: const Color(0xFF43A047),
                onTap: () => setState(() {
                  _drawAnimalMode = true;
                  _strokes.clear();
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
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
                        fontSize: 15,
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
                    _strokes.clear();
                  });
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // Toolbar: Pensil, Penghapus, dan Bersihkan (Hapus Semua)
        Row(
          children: [
            _buildToolButton(
              icon: Icons.edit_rounded,
              label: 'Pensil',
              active: _activeTool == _CanvasTool.pencil,
              activeColor: const Color(0xFFFF8C00),
              onTap: () => setState(() {
                _activeTool = _activeTool == _CanvasTool.pencil
                    ? _CanvasTool.scroll
                    : _CanvasTool.pencil;
              }),
            ),
            const SizedBox(width: 8),
            _buildToolButton(
              icon: Icons.auto_fix_normal_rounded,
              label: 'Penghapus',
              active: _activeTool == _CanvasTool.eraser,
              activeColor: const Color(0xFF1E88E5),
              onTap: () => setState(() {
                _activeTool = _activeTool == _CanvasTool.eraser
                    ? _CanvasTool.scroll
                    : _CanvasTool.eraser;
              }),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => setState(() => _strokes.clear()),
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
              label: const Text('Hapus Semua', style: TextStyle(color: Colors.red, fontSize: 12)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          _activeTool == _CanvasTool.pencil
              ? 'Mode Pensil aktif: gambar/warnai di papan tulis.'
              : _activeTool == _CanvasTool.eraser
                  ? 'Mode Penghapus aktif: usap bagian yang ingin dihapus.'
                  : 'Mode Scroll: ketuk ikon Pensil untuk mulai menggambar.',
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        const SizedBox(height: 10),

        // Papan Tulis (FittedBox agar teks tidak pernah terpotong di layar HP kecil!)
        Container(
          height: 260,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: canDraw ? const Color(0xFFFF8C00) : const Color(0xFFFFCC80),
              width: canDraw ? 2.5 : 2,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    currentGuide,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 120,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _FreeDrawPainter(_strokes),
                ),
              ),
              if (canDraw)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (d) {
                      setState(() {
                        _strokes.add(_DrawnStroke(
                          points: [d.localPosition],
                          color: _brushColor,
                          width: _activeTool == _CanvasTool.eraser ? 22.0 : 9.0,
                          isEraser: _activeTool == _CanvasTool.eraser,
                        ));
                      });
                    },
                    onPanUpdate: (d) {
                      if (_strokes.isEmpty) return;
                      setState(() {
                        _strokes.last.points.add(d.localPosition);
                      });
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Palet Warna Lengkap (8 warna ceria)
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: colors.map((c) {
            final selected = _brushColor == c && _activeTool == _CanvasTool.pencil;
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              mouseCursor: SystemMouseCursors.click,
              onTap: () => setState(() {
                _brushColor = c;
                _activeTool = _CanvasTool.pencil;
              }),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? Colors.black87 : Colors.grey.shade300,
                    width: selected ? 3 : 1.5,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required bool active,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: active ? activeColor : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        mouseCursor: SystemMouseCursors.click,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? activeColor : Colors.grey.shade300,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: active ? Colors.white : Colors.black87),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: active ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLetterSoundsView(List<LevelData> items, bool isArabic, int unlockedCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ketuk 🔊 untuk mendengarkan, atau 🎤 untuk latihan mengucapkan:',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        if (_practiceVoiceResult != null) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _practiceVoiceCorrect
                  ? const Color(0xFFE8F5E9)
                  : (_listeningIndex != null ? const Color(0xFFFFF3E0) : const Color(0xFFFFEBEE)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _practiceVoiceResult!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: _practiceVoiceCorrect
                    ? const Color(0xFF1B5E20)
                    : (_listeningIndex != null ? const Color(0xFFE65100) : Colors.red.shade800),
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        ...List.generate(items.length, (i) {
          final item = items[i];
          final isLocked = i >= unlockedCount;
          final isPlaying = _playingSoundIndex == i;
          final isListening = _listeningIndex == i;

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
                        content: Text('Selesaikan level sebelumnya di Home untuk membuka materi ini! 🔒'),
                        backgroundColor: Colors.orange,
                        duration: Duration(seconds: 2),
                      ),
                    );
                    return;
                  }
                  _playLetterSound(i, item.ttsText, isArabic);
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
                        width: 58,
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isLocked
                              ? Colors.grey.shade300
                              : const Color(0xFFF3E5F5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            item.symbol,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: isLocked
                                  ? Colors.grey.shade600
                                  : const Color(0xFF7B1FA2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: isLocked ? Colors.grey : const Color(0xFF2D3142),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              isLocked
                                  ? 'Terkunci • ${item.subtitle}'
                                  : item.helperTip,
                              style: TextStyle(
                                fontSize: 12,
                                color: isLocked ? Colors.grey : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isLocked)
                        const Icon(Icons.lock_rounded, color: Colors.grey, size: 24)
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Dengarkan',
                              onPressed: () => _playLetterSound(i, item.ttsText, isArabic),
                              icon: Icon(
                                isPlaying ? Icons.graphic_eq : Icons.volume_up_rounded,
                                color: const Color(0xFF1E88E5),
                                size: 24,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Ucapkan',
                              onPressed: () => _practiceSpeak(i, item),
                              icon: Icon(
                                isListening ? Icons.stop_circle : Icons.mic_rounded,
                                color: isListening ? Colors.red : const Color(0xFFFF8C00),
                                size: 24,
                              ),
                            ),
                          ],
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
  final List<_DrawnStroke> strokes;
  _FreeDrawPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    // Gunakan saveLayer + BlendMode.clear agar penghapus hanya menghapus coretan warna
    // tanpa menutupi/menghapus gambar atau huruf panduan di belakangnya.
    canvas.saveLayer(Offset.zero & size, Paint());
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.isEraser ? Colors.transparent : stroke.color
        ..blendMode = stroke.isEraser ? BlendMode.clear : BlendMode.srcOver
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke.width;
      for (int i = 0; i < stroke.points.length - 1; i++) {
        canvas.drawLine(stroke.points[i], stroke.points[i + 1], paint);
      }
      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, stroke.width / 2, paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FreeDrawPainter oldDelegate) => true;
}
