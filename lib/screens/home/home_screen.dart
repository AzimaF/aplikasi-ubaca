import 'dart:convert';
import 'package:flutter/material.dart';
import '../../services/app_state.dart';
import '../main_navigation.dart';
import '../training/lesson_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> _readingLevelsId = const [
    {'id': 1, 'title': 'Huruf Vokal A-U', 'subtitle': 'Fonik & Bunyi Dasar', 'icon': Icons.star},
    {'id': 2, 'title': 'Huruf B, C, D', 'subtitle': 'Suku Kata Ringan', 'icon': Icons.menu_book},
    {'id': 3, 'title': 'Suku Kata Ba-Bi-Bu', 'subtitle': 'Gabung 2 Huruf', 'icon': Icons.record_voice_over},
    {'id': 4, 'title': 'Kata 2 Suku Kata', 'subtitle': 'Bu-ku, Ba-ju, Bo-la', 'icon': Icons.auto_stories},
    {'id': 5, 'title': 'Tantangan Membaca', 'subtitle': 'Evaluasi Unit 1', 'icon': Icons.emoji_events},
    {'id': 6, 'title': 'Kalimat Pendek', 'subtitle': 'Unit 2: Membaca Lancar', 'icon': Icons.workspace_premium},
  ];

  final List<Map<String, dynamic>> _writingLevelsId = const [
    {'id': 1, 'title': 'Garis & Lengkung', 'subtitle': 'Motorik Halus', 'icon': Icons.edit},
    {'id': 2, 'title': 'Tulis Huruf A - E', 'subtitle': 'Ikuti Titik Panduan', 'icon': Icons.draw},
    {'id': 3, 'title': 'Tulis Huruf F - J', 'subtitle': 'Latihan Goresan', 'icon': Icons.brush},
    {'id': 4, 'title': 'Tulis Suku Kata', 'subtitle': 'Ba, Bi, Bu, Be, Bo', 'icon': Icons.create},
    {'id': 5, 'title': 'Tulis Kata Pendek', 'subtitle': 'Tantangan Unit 1', 'icon': Icons.emoji_events},
    {'id': 6, 'title': 'Menulis Kalimat', 'subtitle': 'Unit 2: Penulis Cilik', 'icon': Icons.workspace_premium},
  ];

  final List<Map<String, dynamic>> _readingLevelsAr = const [
    {'id': 1, 'title': 'Huruf Ba (ب)', 'subtitle': 'Fonik & Lafal Iqro 1', 'icon': Icons.star},
    {'id': 2, 'title': 'Huruf Ta (ت)', 'subtitle': 'Makhraj & Bunyi', 'icon': Icons.menu_book},
    {'id': 3, 'title': 'Huruf Tsa (ث)', 'subtitle': 'Pelafalan Lembut', 'icon': Icons.record_voice_over},
    {'id': 4, 'title': 'Huruf Jim (ج)', 'subtitle': 'Kata Arab Bergambar', 'icon': Icons.auto_stories},
    {'id': 5, 'title': 'Huruf Ha (ح)', 'subtitle': 'Tantangan Unit 1', 'icon': Icons.emoji_events},
    {'id': 6, 'title': 'Gabung Harakat', 'subtitle': 'Unit 2: Iqro Lancar', 'icon': Icons.workspace_premium},
  ];

  final List<Map<String, dynamic>> _writingLevelsAr = const [
    {'id': 1, 'title': 'Tulis Alif & Ba (ا ب)', 'subtitle': 'Goresan Kanan ke Kiri', 'icon': Icons.edit},
    {'id': 2, 'title': 'Tulis Ta & Tsa (ت ث)', 'subtitle': 'Ikuti Titik Panduan', 'icon': Icons.draw},
    {'id': 3, 'title': 'Tulis Jim & Ha (ج ح)', 'subtitle': 'Latihan Lengkung', 'icon': Icons.brush},
    {'id': 4, 'title': 'Sambung 2 Huruf', 'subtitle': 'Huruf Hijaiyah Sambung', 'icon': Icons.create},
    {'id': 5, 'title': 'Tulis Kata Arab', 'subtitle': 'Tantangan Unit 1', 'icon': Icons.emoji_events},
    {'id': 6, 'title': 'Menulis Harakat', 'subtitle': 'Unit 2: Penulis Iqro', 'icon': Icons.workspace_premium},
  ];

  void _showLanguagePicker() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Pilih Bahasa Belajar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption(
              ctx: ctx,
              code: 'id',
              flag: '🇮🇩',
              title: 'Bahasa Indonesia',
              subtitle: 'Alfabet Latin (A-Z) & Suku Kata',
            ),
            const SizedBox(height: 10),
            _buildLanguageOption(
              ctx: ctx,
              code: 'ar',
              flag: '🇸🇦',
              title: 'Bahasa Arab',
              subtitle: 'Huruf Hijaiyah (ا - ي) & Iqro',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption({
    required BuildContext ctx,
    required String code,
    required String flag,
    required String title,
    required String subtitle,
  }) {
    final isSelected = appState.selectedLanguage == code;
    return Material(
      color: isSelected ? const Color(0xFFFFF3E0) : const Color(0xFFF5F7FA),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        mouseCursor: SystemMouseCursors.click,
        onTap: () {
          appState.setLanguage(code);
          Navigator.pop(ctx);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Bahasa belajar diubah ke $title $flag'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? const Color(0xFFFF8C00) : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, color: Color(0xFFFF8C00), size: 22),
            ],
          ),
        ),
      ),
    );
  }

  void _openTraining(Map<String, dynamic> level, bool isLocked) {
    if (isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selesaikan level sebelumnya untuk membuka "${level['title']}"! 🔒'),
          backgroundColor: Colors.orange.shade800,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final isArabic = appState.selectedLanguage == 'ar';
    final isWriting = appState.isWritingTrack;
    final accentColor = isWriting ? const Color(0xFFFF8C00) : const Color(0xFF00C853);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(level['icon'] as IconData, color: accentColor, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level['title'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      Text(
                        '${level['subtitle']} • 3 Sub-Latihan',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSubPreviewRow('1', 'Kenali Huruf & Bunyi', accentColor),
            const SizedBox(height: 8),
            _buildSubPreviewRow(
              '2',
              isWriting ? 'Latihan Menulis di Papan' : 'Kuis Tebak Huruf & Kata',
              accentColor,
            ),
            const SizedBox(height: 8),
            _buildSubPreviewRow(
              '3',
              isWriting ? 'Evaluasi Bentuk Huruf' : 'Susun Suku Kata Interaktif',
              accentColor,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LessonScreen(
                      levelId: level['id'] as int,
                      levelTitle: level['title'] as String,
                      isArabic: isArabic,
                      isWriting: isWriting,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text(
                'MULAI PELAJARAN  +10 ⭐',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubPreviewRow(String number, String label, Color color) {
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: color.withValues(alpha: 0.15),
          child: Text(
            number,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
          ),
        ),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF2D3142))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isWriting = appState.isWritingTrack;
        final isArabic = appState.selectedLanguage == 'ar';
        final levels = isArabic
            ? (isWriting ? _writingLevelsAr : _readingLevelsAr)
            : (isWriting ? _writingLevelsId : _readingLevelsId);
        final completedCount = appState.completedLetters;
        final unitColor = isWriting ? const Color(0xFFFF8C00) : const Color(0xFF9C4DFF);
        final unitShadow = isWriting ? const Color(0xFFD86B00) : const Color(0xFF7B2CBF);

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FE),
          body: SafeArea(
            child: Column(
              children: [
                _buildTopStatsBar(),
                _buildTrackSelector(isWriting),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    child: Column(
                      children: [
                        _buildUnitBanner(
                          isWriting: isWriting,
                          isArabic: isArabic,
                          color: unitColor,
                          shadowColor: unitShadow,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          isArabic
                              ? (isWriting
                                  ? 'Latihan menulis huruf Hijaiyah & harakat bertahap'
                                  : 'Mengenal huruf Hijaiyah, makhraj, dan membaca Iqro')
                              : (isWriting
                                  ? 'Latihan menulis huruf alfabet & kata Bahasa Indonesia'
                                  : 'Mengenal alfabet, suku kata, dan membaca lancar'),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 22),
                        _buildDuolingoPath(levels, completedCount, isWriting),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopStatsBar() {
    ImageProvider? photoProvider;
    if (appState.photoBase64.isNotEmpty) {
      try {
        photoProvider = MemoryImage(base64Decode(appState.photoBase64));
      } catch (_) {
        photoProvider = null;
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(24),
            mouseCursor: SystemMouseCursors.click,
            onTap: () => MainNavigation.switchTab(context, 3),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFFFE0B2),
              backgroundImage: photoProvider,
              child: photoProvider == null
                  ? const Icon(Icons.person, color: Color(0xFFE65100), size: 22)
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${appState.userName}!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF2D3142),
                  ),
                ),
                Text(
                  'Level ${appState.currentLevel}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          _buildLanguagePill(),
          const SizedBox(width: 8),
          _buildStatPill(
            icon: Icons.star_rounded,
            color: const Color(0xFFFFB300),
            value: '${appState.stars}',
          ),
          const SizedBox(width: 8),
          _buildStatPill(
            icon: Icons.local_fire_department_rounded,
            color: const Color(0xFFFF5722),
            value: '${appState.currentStreak}',
          ),
        ],
      ),
    );
  }

  Widget _buildLanguagePill() {
    final isArabic = appState.selectedLanguage == 'ar';
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        mouseCursor: SystemMouseCursors.click,
        onTap: _showLanguagePicker,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFE0B2), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(isArabic ? '🇸🇦' : '🇮🇩', style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 4),
              Text(
                isArabic ? 'AR' : 'ID',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Color(0xFF2D3142),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, size: 15, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatPill({
    required IconData icon,
    required Color color,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackSelector(bool isWriting) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFEDEFF5),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildTrackButton(
                label: 'Belajar Membaca',
                icon: Icons.menu_book_rounded,
                selected: !isWriting,
                activeColor: const Color(0xFF9C4DFF),
                onTap: () => appState.setWritingTrack(false),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _buildTrackButton(
                label: 'Belajar Menulis',
                icon: Icons.edit_rounded,
                selected: isWriting,
                activeColor: const Color(0xFFFF8C00),
                onTap: () => appState.setWritingTrack(true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackButton({
    required String label,
    required IconData icon,
    required bool selected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? activeColor : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        mouseCursor: SystemMouseCursors.click,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? Colors.white : Colors.black54),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: selected ? Colors.white : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnitBanner({
    required bool isWriting,
    required bool isArabic,
    required Color color,
    required Color shadowColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            offset: const Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${isArabic ? "BAHASA ARAB" : "BAHASA INDONESIA"} • UNIT ${appState.currentLevel}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isArabic
                      ? (isWriting
                          ? 'Menulis Huruf Hijaiyah Dasar'
                          : 'Mengenal Huruf Hijaiyah & Iqro')
                      : (isWriting
                          ? 'Menulis Huruf & Suku Kata Dasar'
                          : 'Mengenal Huruf & Pelafalan Dasar'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isWriting ? Icons.draw_rounded : Icons.menu_book_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDuolingoPath(
    List<Map<String, dynamic>> levels,
    int completedCount,
    bool isWriting,
  ) {
    // Pola zig-zag horizontal ala Duolingo (-1.0 kiri, 0.0 tengah, 1.0 kanan)
    const offsets = [0.0, -0.45, -0.65, -0.2, 0.35, 0.0];

    return Column(
      children: List.generate(levels.length, (index) {
        final level = levels[index];
        final isCompleted = index < completedCount;
        final isCurrent = index == completedCount;
        final isLocked = index > completedCount;
        final alignX = offsets[index % offsets.length];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Align(
            alignment: Alignment(alignX, 0),
            child: _buildLevelNode(
              level: level,
              isCompleted: isCompleted,
              isCurrent: isCurrent,
              isLocked: isLocked,
              isWriting: isWriting,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildLevelNode({
    required Map<String, dynamic> level,
    required bool isCompleted,
    required bool isCurrent,
    required bool isLocked,
    required bool isWriting,
  }) {
    final Color mainColor;
    final Color shadowColor;
    final IconData icon;

    if (isCompleted) {
      mainColor = const Color(0xFFFFC107);
      shadowColor = const Color(0xFFD39E00);
      icon = Icons.check_rounded;
    } else if (isCurrent) {
      mainColor = isWriting ? const Color(0xFFFF8C00) : const Color(0xFF00C853);
      shadowColor = isWriting ? const Color(0xFFD86B00) : const Color(0xFF009624);
      icon = level['icon'] as IconData;
    } else {
      mainColor = const Color(0xFFE0E0E0);
      shadowColor = const Color(0xFFBDBDBD);
      icon = Icons.lock_rounded;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isCurrent)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: mainColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: mainColor.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              'MULAI',
              style: TextStyle(
                color: mainColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 0.8,
              ),
            ),
          ),
        InkWell(
          borderRadius: BorderRadius.circular(50),
          mouseCursor: SystemMouseCursors.click,
          onTap: () => _openTraining(level, isLocked),
          child: SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (isCurrent)
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: mainColor.withValues(alpha: 0.35),
                        width: 4.5,
                      ),
                    ),
                  ),
                Transform.translate(
                  offset: const Offset(0, -3),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: mainColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: shadowColor,
                          offset: const Offset(0, 6),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: isLocked ? Colors.grey.shade600 : Colors.white,
                      size: 34,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          level['title'] as String,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: isLocked ? Colors.grey : const Color(0xFF2D3142),
          ),
        ),
        Text(
          level['subtitle'] as String,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }
}
