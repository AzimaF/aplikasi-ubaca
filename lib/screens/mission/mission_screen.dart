import 'package:flutter/material.dart';
import '../../services/app_state.dart';

class MissionScreen extends StatelessWidget {
  const MissionScreen({super.key});

  String _indonesianMonth(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  int _daysRemainingInMonth(DateTime now) {
    final nextMonth = DateTime(now.year, now.month + 1, 1);
    return nextMonth.difference(DateTime(now.year, now.month, now.day)).inDays;
  }

  int _daysRemainingInYear(DateTime now) {
    final nextYear = DateTime(now.year + 1, 1, 1);
    return nextYear.difference(DateTime(now.year, now.month, now.day)).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthName = _indonesianMonth(now.month);
    final daysLeftMonth = _daysRemainingInMonth(now);
    final daysLeftYear = _daysRemainingInYear(now);

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final letters = appState.completedLetters;
        final stars = appState.stars;
        final streak = appState.currentStreak;

        // Poin misi dihitung dari aktivitas nyata: tiap huruf = 5 poin misi
        final monthlyPoints = (letters * 5).clamp(0, 35);

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FE),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Ungu ala Duolingo Quests
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 26),
                    decoration: const BoxDecoration(
                      color: Color(0xFF7B4DFF),
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Misi $monthName',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 26,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.access_time_filled, color: Colors.white70, size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$daysLeftMonth HARI LAGI',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.emoji_events_rounded,
                                color: Color(0xFFFFD54F),
                                size: 36,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Dapatkan 35 Poin Misi Bulan Ini',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Color(0xFF2D3142),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildProgressBar(
                                current: monthlyPoints,
                                target: 35,
                                color: const Color(0xFF9C4DFF),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader('MISI HARIAN', 'HARI INI'),
                        const SizedBox(height: 12),
                        _buildMissionCard(
                          title: 'Selesaikan 2 pelajaran huruf',
                          current: letters.clamp(0, 2),
                          target: 2,
                          barColor: const Color(0xFF9C4DFF),
                          chestColor: const Color(0xFF42A5F5),
                        ),
                        const SizedBox(height: 12),
                        _buildMissionCard(
                          title: 'Kumpulkan 20 Bintang belajar',
                          current: stars.clamp(0, 20),
                          target: 20,
                          barColor: const Color(0xFFFF8C00),
                          chestColor: const Color(0xFFAB47BC),
                        ),
                        const SizedBox(height: 12),
                        _buildMissionCard(
                          title: 'Jaga belajar rutin minimal 1 hari',
                          current: streak.clamp(0, 1),
                          target: 1,
                          barColor: const Color(0xFF00C853),
                          chestColor: const Color(0xFFFF7043),
                        ),
                        const SizedBox(height: 26),

                        _buildSectionHeader('MISI BULAN $monthName'.toUpperCase(), '$daysLeftMonth HARI'),
                        const SizedBox(height: 12),
                        _buildMissionCard(
                          title: 'Selesaikan 10 huruf membaca/menulis',
                          current: letters.clamp(0, 10),
                          target: 10,
                          barColor: const Color(0xFF29B6F6),
                          chestColor: const Color(0xFFFFB300),
                        ),
                        const SizedBox(height: 12),
                        _buildMissionCard(
                          title: 'Belajar rutin selama 7 hari',
                          current: streak.clamp(0, 7),
                          target: 7,
                          barColor: const Color(0xFF66BB6A),
                          chestColor: const Color(0xFFEC407A),
                        ),
                        const SizedBox(height: 26),

                        _buildSectionHeader('MISI TAHUN ${now.year}', '$daysLeftYear HARI'),
                        const SizedBox(height: 12),
                        _buildMissionCard(
                          title: 'Capai 50 huruf selesai di tahun ${now.year}',
                          current: letters.clamp(0, 50),
                          target: 50,
                          barColor: const Color(0xFFFF7043),
                          chestColor: const Color(0xFFFFC107),
                        ),
                        const SizedBox(height: 12),
                        _buildMissionCard(
                          title: 'Kumpulkan 500 Bintang sepanjang tahun',
                          current: stars.clamp(0, 500),
                          target: 500,
                          barColor: const Color(0xFF7E57C2),
                          chestColor: const Color(0xFF26A69A),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, String trailing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: Colors.grey,
            letterSpacing: 0.8,
          ),
        ),
        Row(
          children: [
            const Icon(Icons.schedule, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text(
              trailing,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMissionCard({
    required String title,
    required int current,
    required int target,
    required Color barColor,
    required Color chestColor,
  }) {
    final isDone = current >= target;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF2D3142),
                  ),
                ),
                const SizedBox(height: 10),
                _buildProgressBar(
                  current: current,
                  target: target,
                  color: isDone ? const Color(0xFF00C853) : barColor,
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDone
                  ? const Color(0xFFE8F5E9)
                  : chestColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isDone ? Icons.check_circle_rounded : Icons.card_giftcard_rounded,
              color: isDone ? const Color(0xFF00C853) : chestColor,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar({
    required int current,
    required int target,
    required Color color,
  }) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;

    return Stack(
      alignment: Alignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 20,
            backgroundColor: const Color(0xFFE8EAF0),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        Text(
          '$current / $target',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11,
            color: progress > 0.45 ? Colors.white : const Color(0xFF2D3142),
          ),
        ),
      ],
    );
  }
}
