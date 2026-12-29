import 'package:flutter/material.dart';
import '../../services/app_state.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  int _currentLetterIndex = 0;
  bool _isSpeaking = false;
  bool _isRecording = false;
  bool _hasRecorded = false;
  final List<Offset?> _strokePoints = [];

  final List<Map<String, dynamic>> _letters = [
    {
      'arabic': 'ب',
      'latin': 'Bb',
      'titleArabic': 'Ba (Iqro 1)',
      'titleLatin': 'Bebas',
      'tip': 'Rapatkan kedua bibir lembut, lalu hembuskan: "BA!"',
      'wordLatin': 'Bu-ku',
      'wordDesc': 'Alfabet Latin',
      'wordArabic': 'Baitun (بَيْتٌ)',
      'wordArabicDesc': 'Arti: Rumah',
      'audioText': 'BA',
    },
    {
      'arabic': 'ت',
      'latin': 'Tt',
      'titleArabic': 'Ta (Iqro 1)',
      'titleLatin': 'Taman',
      'tip': 'Ujung lidah menempel di pangkal gigi seri atas: "TA!"',
      'wordLatin': 'Ta-li',
      'wordDesc': 'Alfabet Latin',
      'wordArabic': 'Tamrun (تَمْرٌ)',
      'wordArabicDesc': 'Arti: Kurma',
      'audioText': 'TA',
    },
    {
      'arabic': 'ث',
      'latin': 'Ss',
      'titleArabic': 'Tsa (Iqro 1)',
      'titleLatin': 'Satu',
      'tip': 'Ujung lidah sedikit keluar di antara gigi atas & bawah: "TSA!"',
      'wordLatin': 'Sa-pi',
      'wordDesc': 'Alfabet Latin',
      'wordArabic': 'Tsaubun (ثَوْبٌ)',
      'wordArabicDesc': 'Arti: Baju',
      'audioText': 'TSA',
    },
    {
      'arabic': 'ج',
      'latin': 'Jj',
      'titleArabic': 'Jim (Iqro 1)',
      'titleLatin': 'Jari',
      'tip': 'Tengah lidah menyentuh langit-langit mulut: "JA!"',
      'wordLatin': 'Ja-ri',
      'wordDesc': 'Alfabet Latin',
      'wordArabic': 'Jamalun (جَمَلٌ)',
      'wordArabicDesc': 'Arti: Unta',
      'audioText': 'JIM',
    },
    {
      'arabic': 'ح',
      'latin': 'Hh',
      'titleArabic': 'Ha (Iqro 1)',
      'titleLatin': 'Hati',
      'tip': 'Tenggorokan bagian tengah bersih tanpa serak: "HA!"',
      'wordLatin': 'Ha-ri',
      'wordDesc': 'Alfabet Latin',
      'wordArabic': 'Hadiiqoh (حَدِيقَة)',
      'wordArabicDesc': 'Arti: Kebun',
      'audioText': 'HA',
    },
  ];

  void _playPronunciation(String sound) {
    setState(() => _isSpeaking = true);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.volume_up, color: Colors.white),
            const SizedBox(width: 10),
            Text('🔊 Suara: "$sound" bersuara riang & jelas!'),
          ],
        ),
        backgroundColor: const Color(0xFF1565C0),
        duration: const Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  void _recordVoice(String sound) {
    setState(() {
      _isRecording = true;
      _hasRecorded = false;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.mic, color: Colors.white),
            const SizedBox(width: 10),
            Text('Mendengarkan suara adik... Ucapkan "$sound"!'),
          ],
        ),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(milliseconds: 2000), () {
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _hasRecorded = true;
      });
      appState.addStars(5);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.star, color: Colors.amber),
              const SizedBox(width: 8),
              Text('Hebat! Pengucapan "$sound" sangat tepat! (+5 ⭐)'),
            ],
          ),
          backgroundColor: const Color(0xFF00C853),
          duration: const Duration(seconds: 2),
        ),
      );
    });
  }

  void _nextLetter() {
    appState.completeLetter();
    _strokePoints.clear();
    _hasRecorded = false;

    if (_currentLetterIndex < _letters.length - 1) {
      setState(() {
        _currentLetterIndex++;
      });
    } else {
      // Completed all letters in this session
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.orange, size: 28),
              SizedBox(width: 10),
              Text('Hore! Misi Selesai! 🎉'),
            ],
          ),
          content: Text(
            'Luar biasa! Kamu telah mempelajari semua huruf pada sesi ini. Total bintangmu sekarang: ${appState.stars} ⭐.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => _currentLetterIndex = 0);
              },
              child: const Text('Mulai Lagi dari Awal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF8C00)),
              child: const Text('Hebat!', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final currentLetter = _letters[_currentLetterIndex];
        final isWriting = appState.isWritingTrack;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FE),
          appBar: _buildAppBar(),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLevelHeader(),
                const SizedBox(height: 16),
                _buildToggleButtons(isWriting),
                const SizedBox(height: 20),
                if (!isWriting) ...[
                  _buildMainTrainingArea(currentLetter),
                  const SizedBox(height: 20),
                  const Text(
                    'Contoh Kata Bergambar',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF2D3142)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildImageExample(currentLetter['wordLatin'], currentLetter['wordDesc'], Icons.menu_book)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildImageExample(currentLetter['wordArabic'], currentLetter['wordArabicDesc'], Icons.auto_awesome)),
                    ],
                  ),
                ] else ...[
                  _buildWritingCanvasArea(currentLetter),
                ],
                const SizedBox(height: 20),
                _buildXpCard(),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _nextLetter,
                    icon: Text(
                      _currentLetterIndex < _letters.length - 1 ? 'Lanjut ke Huruf Berikutnya' : 'Selesaikan Petualangan Ini! 🏆',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    label: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8C00),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF8F9FE),
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.star_rounded, color: Color(0xFFFF8C00)),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ubaca',
                style: TextStyle(
                  color: Color(0xFF2D3142),
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              Text('Latihan Interaktif', style: TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLevelHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.school, color: Color(0xFF1565C0), size: 16),
              const SizedBox(width: 6),
              Text(
                appState.selectedLanguage == 'ar'
                    ? 'Level ${appState.currentLevel}: Bahasa Arab (Iqro)'
                    : 'Level ${appState.currentLevel}: Bahasa Indonesia',
                style: const TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Huruf ${_currentLetterIndex + 1} / ${_letters.length}',
            style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildToggleButtons(bool isWriting) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE8EAF6),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => appState.setWritingTrack(false),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: !isWriting ? const Color(0xFFFF8C00) : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: !isWriting
                      ? [
                          BoxShadow(
                            color: const Color(0xFFFF8C00).withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.volume_up, color: !isWriting ? Colors.white : Colors.black54, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Cara Pelafalan',
                      style: TextStyle(
                        color: !isWriting ? Colors.white : Colors.black54,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => appState.setWritingTrack(true),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isWriting ? const Color(0xFFFF8C00) : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: isWriting
                      ? [
                          BoxShadow(
                            color: const Color(0xFFFF8C00).withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.edit, color: isWriting ? Colors.white : Colors.black54, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Cara Penulisan',
                      style: TextStyle(
                        color: isWriting ? Colors.white : Colors.black54,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainTrainingArea(Map<String, dynamic> currentLetter) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE0B2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Huruf ke-${_currentLetterIndex + 1} Hijaiyah & Alfabet',
              style: const TextStyle(color: Color(0xFFE65100), fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      currentLetter['arabic'],
                      style: const TextStyle(fontSize: 60, color: Color(0xFF8D6E63), fontWeight: FontWeight.bold),
                    ),
                    Text(currentLetter['titleArabic'], style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ),
              Container(width: 1, height: 60, color: Colors.grey[300]),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      currentLetter['latin'],
                      style: const TextStyle(fontSize: 48, color: Color(0xFF1565C0), fontWeight: FontWeight.bold),
                    ),
                    Text(currentLetter['titleLatin'], style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE8EAF6),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(Icons.face, color: Colors.orange, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Tips Ceria: ', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD84315))),
                        TextSpan(text: currentLetter['tip']),
                      ],
                    ),
                    style: const TextStyle(fontSize: 12, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSpeaking ? null : () => _playPronunciation(currentLetter['audioText']),
              icon: Icon(_isSpeaking ? Icons.graphic_eq : Icons.volume_up, color: Colors.white),
              label: Text(
                _isSpeaking ? 'Memutar Suara...' : 'Dengarkan Suara "${currentLetter['audioText']}"',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF42A5F5),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isRecording ? null : () => _recordVoice(currentLetter['audioText']),
              icon: Icon(
                _hasRecorded ? Icons.check_circle : Icons.mic,
                color: _hasRecorded ? Colors.green.shade800 : Colors.green.shade900,
              ),
              label: Text(
                _isRecording
                    ? 'Mendengarkan...'
                    : (_hasRecorded ? 'Terekam Bagus! Rekam Lagi?' : 'Ucapkan & Rekam Suaramu!'),
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF69F0AE),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWritingCanvasArea(Map<String, dynamic> currentLetter) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tulis Huruf: ${currentLetter['arabic']} & ${currentLetter['latin']}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D3142)),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Hapus Goresan',
                onPressed: () {
                  setState(() => _strokePoints.clear());
                },
              ),
            ],
          ),
          const Text(
            'Gunakan jarimu untuk meniru bentuk huruf di papan tulis bawah ini:',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FE),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.orange.shade200, width: 2),
            ),
            child: Stack(
              children: [
                // Background reference letter watermark
                Center(
                  child: Text(
                    currentLetter['arabic'],
                    style: TextStyle(
                      fontSize: 130,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.withValues(alpha: 0.15),
                    ),
                  ),
                ),
                GestureDetector(
                  onPanUpdate: (DragUpdateDetails details) {
                    RenderBox? renderBox = context.findRenderObject() as RenderBox?;
                    if (renderBox != null) {
                      setState(() {
                        _strokePoints.add(details.localPosition);
                      });
                    }
                  },
                  onPanEnd: (DragEndDetails details) {
                    setState(() {
                      _strokePoints.add(null);
                    });
                  },
                  child: CustomPaint(
                    painter: _DrawingPainter(_strokePoints),
                    size: Size.infinite,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() => _strokePoints.clear()),
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Hapus'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  appState.addStars(5);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tulisan adik sangat rapi! ⭐ (+5 Bintang)'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                icon: const Icon(Icons.check, size: 16, color: Colors.white),
                label: const Text('Simpan Goresan', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00C853)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageExample(String title, String subtitle, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF3E0),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Center(child: Icon(icon, color: const Color(0xFFFF8C00), size: 36)),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D3142)),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildXpCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Color(0xFFFFCC80), shape: BoxShape.circle),
            child: const Icon(Icons.star, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Poin Bintang Belajar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(
                  '${appState.stars} bintang telah terkumpul',
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            '+${appState.stars} ⭐',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFFF8C00)),
          ),
        ],
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  final List<Offset?> points;
  _DrawingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = const Color(0xFF1565C0)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}
