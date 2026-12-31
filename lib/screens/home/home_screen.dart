import 'dart:convert';
import 'package:flutter/material.dart';
import '../../data/curriculum_data.dart';
import '../../services/app_state.dart';
import '../main_navigation.dart';
import '../training/lesson_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    }
  }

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
          _scrollToTop();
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

  void _openTraining(LevelData level, bool isLocked) {
    if (isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selesaikan level sebelumnya untuk membuka "${level.title}"! 🔒'),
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
                  child: Icon(level.icon, color: accentColor, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      Text(
                        '${level.subtitle} • 3 Sub-Latihan',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSubPreviewRow('1', isWriting ? 'Kenali Bentuk Tulisan' : 'Dengarkan & Ucapkan Suara', accentColor),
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
                      levelId: level.id,
                      levelTitle: level.title,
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
        final units = CurriculumData.getUnits(isArabic);
        final completedCount = appState.completedLetters;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FE),
          body: SafeArea(
            child: Column(
              children: [
                _buildTopStatsBar(),
                _buildTrackSelector(isWriting),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                    child: Column(
                      children: units.map((unit) {
                        return Column(
                          children: [
                            _buildUnitBanner(
                              unit: unit,
                              isWriting: isWriting,
                            ),
                            const SizedBox(height: 18),
                            _buildDuolingoPath(unit.levels, completedCount, isWriting),
                            const SizedBox(height: 24),
                          ],
                        );
                      }).toList(),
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
                activeColor: const Color(0xFFFF8C00),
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
    required UnitData unit,
    required bool isWriting,
  }) {
    final bannerColor = !isWriting ? const Color(0xFFFF8C00) : unit.color;
    final bannerShadow = !isWriting ? const Color(0xFFD86B00) : unit.shadowColor;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bannerColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: bannerShadow,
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
                  unit.headerTitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  unit.headerSubtitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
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
    List<LevelData> levels,
    int completedCount,
    bool isWriting,
  ) {
    // Pola zig-zag horizontal ala Duolingo (-1.0 kiri, 0.0 tengah, 1.0 kanan)
    const offsets = [0.0, -0.45, -0.65, -0.2, 0.35];

    return Column(
      children: List.generate(levels.length, (index) {
        final level = levels[index];
        final globalIndex = level.id - 1;
        final isCompleted = globalIndex < completedCount;
        final isCurrent = globalIndex == completedCount;
        final isLocked = appState.isDeveloperAccount ? false : globalIndex > completedCount;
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
    required LevelData level,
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
      mainColor = const Color(0xFFFF8C00);
      shadowColor = const Color(0xFFD86B00);
      icon = level.icon;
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
          level.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: isLocked ? Colors.grey : const Color(0xFF2D3142),
          ),
        ),
        Text(
          level.subtitle,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }
}
