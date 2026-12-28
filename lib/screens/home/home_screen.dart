import 'dart:convert';
import 'package:flutter/material.dart';
import '../../services/app_state.dart';
import '../main_navigation.dart';
import '../training/training_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> _readingLevels = const [
    {'id': 1, 'title': 'Huruf Ba (ب)', 'subtitle': 'Fonik & Lafal Dasar', 'icon': Icons.star},
    {'id': 2, 'title': 'Huruf Ta (ت)', 'subtitle': 'Suku Kata Ringan', 'icon': Icons.menu_book},
    {'id': 3, 'title': 'Huruf Tsa (ث)', 'subtitle': 'Makhraj & Bunyi', 'icon': Icons.record_voice_over},
    {'id': 4, 'title': 'Huruf Jim (ج)', 'subtitle': 'Kata Bergambar', 'icon': Icons.auto_stories},
    {'id': 5, 'title': 'Huruf Ha (ح)', 'subtitle': 'Tantangan Unit 1', 'icon': Icons.emoji_events},
    {'id': 6, 'title': 'Gabung Suku Kata', 'subtitle': 'Unit 2: Membaca Lancar', 'icon': Icons.workspace_premium},
  ];

  final List<Map<String, dynamic>> _writingLevels = const [
    {'id': 1, 'title': 'Garis & Lengkung', 'subtitle': 'Motorik Halus', 'icon': Icons.edit},
    {'id': 2, 'title': 'Tulis Huruf Ba', 'subtitle': 'Ikuti Titik Panduan', 'icon': Icons.draw},
    {'id': 3, 'title': 'Tulis Huruf Ta', 'subtitle': 'Latihan Goresan', 'icon': Icons.brush},
    {'id': 4, 'title': 'Tulis Huruf Tsa', 'subtitle': 'Menulis Rapi', 'icon': Icons.create},
    {'id': 5, 'title': 'Tulis Kata Pendek', 'subtitle': 'Tantangan Unit 1', 'icon': Icons.emoji_events},
    {'id': 6, 'title': 'Menulis Kalimat', 'subtitle': 'Unit 2: Penulis Cilik', 'icon': Icons.workspace_premium},
  ];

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

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TrainingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isWriting = appState.isWritingTrack;
        final levels = isWriting ? _writingLevels : _readingLevels;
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
                          color: unitColor,
                          shadowColor: unitShadow,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          isWriting
                              ? 'Latihan menulis huruf & kata bertahap'
                              : 'Mengenal huruf, bunyi, dan membaca lancar',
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
            onTap: () => MainNavigation.switchTab(context, 2),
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
                  'BAGIAN 1, UNIT ${appState.currentLevel}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isWriting
                      ? 'Menulis Huruf & Suku Kata Dasar'
                      : 'Mengenal Huruf & Pelafalan Dasar',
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
          borderRadius: BorderRadius.circular(46),
          mouseCursor: SystemMouseCursors.click,
          onTap: () => _openTraining(level, isLocked),
          child: Container(
            padding: isCurrent ? const EdgeInsets.all(7) : EdgeInsets.zero,
            decoration: isCurrent
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: mainColor.withValues(alpha: 0.35),
                      width: 4,
                    ),
                  )
                : null,
            child: Container(
              width: 74,
              height: 74,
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
