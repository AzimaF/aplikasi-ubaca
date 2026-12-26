import 'package:flutter/material.dart';
import '../../services/app_state.dart';
import '../main_navigation.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FE),
          appBar: _buildAppBar(context),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGreetingCard(),
                const SizedBox(height: 18),
                _buildSummaryCard(),
                const SizedBox(height: 22),
                const Text(
                  'Pilih Petualangan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  ),
                ),
                const SizedBox(height: 14),
                _buildAdventureCard(
                  title: 'Belajar Membaca',
                  subtitle: 'Iqro 1-6 & Fonik Bacaan Latin',
                  icon: Icons.menu_book_rounded,
                  color: const Color(0xFFE3F2FD),
                  iconColor: const Color(0xFF1565C0),
                  buttonText: 'Lanjut Membaca →',
                  buttonColor: const Color(0xFF0277BD),
                  onTap: () {
                    appState.setWritingTrack(false);
                    MainNavigation.switchTab(context, 1);
                  },
                ),
                const SizedBox(height: 14),
                _buildAdventureCard(
                  title: 'Belajar Menulis',
                  subtitle: 'Latihan Goresan Huruf Latin & Hijaiyah',
                  icon: Icons.edit_rounded,
                  color: const Color(0xFFFFF3E0),
                  iconColor: const Color(0xFFE65100),
                  buttonText: 'Mulai Menulis ✍️',
                  buttonColor: const Color(0xFFFF8C00),
                  onTap: () {
                    appState.setWritingTrack(true);
                    MainNavigation.switchTab(context, 1);
                  },
                ),
                const SizedBox(height: 22),
                _buildDailyAdventure(context),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  AppBar _buildAppBar(BuildContext context) {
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
            child: const Icon(Icons.menu_book, color: Color(0xFFFF8C00), size: 20),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ubaca',
                style: TextStyle(
                  color: Color(0xFF2D3142),
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
              Text('Beranda Belajar', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ],
      ),
      actions: [
        _buildTopBadge(Icons.star_rounded, '${appState.stars}', Colors.orange),
        const SizedBox(width: 8),
        _buildTopBadge(Icons.local_fire_department_rounded, '${appState.currentStreak} Hari', Colors.red),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => MainNavigation.switchTab(context, 3),
          child: const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFF8D6E63),
            child: Icon(Icons.person, color: Colors.white, size: 20),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildTopBadge(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildGreetingCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB74D), Color(0xFFFF8C00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF8C00).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '✨ Sahabat ${appState.selectedMascot}',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Halo, ${appState.userName}! 👋',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ayo kumpulkan bintang dari latihan membaca & menulis!',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.pets, color: Colors.white, size: 36),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.show_chart, color: Color(0xFF1565C0), size: 20),
                  SizedBox(width: 8),
                  Text('Progres Belajar Asli', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Level ${appState.currentLevel}',
                  style: const TextStyle(color: Color(0xFF1565C0), fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildSummaryStatItem(
                  icon: Icons.star_rounded,
                  iconColor: Colors.orange,
                  title: 'Bintang Terkumpul',
                  value: '${appState.stars}',
                  subtitle: 'Bintang',
                  bgColor: const Color(0xFFFFF3E0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSummaryStatItem(
                  icon: Icons.verified_outlined,
                  iconColor: Colors.blue,
                  title: 'Huruf Selesai',
                  value: '${appState.completedLetters}',
                  subtitle: 'Huruf',
                  bgColor: const Color(0xFFE3F2FD),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Target Level 1: Pengenalan Huruf', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    Text(
                      '${appState.completedLetters >= 5 ? 100 : (appState.completedLetters * 20)}%',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (appState.completedLetters / 5.0).clamp(0.0, 1.0),
                  backgroundColor: Colors.grey.shade300,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                  borderRadius: BorderRadius.circular(8),
                  minHeight: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStatItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String subtitle,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, color: Colors.black54), maxLines: 1),
                Row(
                  children: [
                    Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdventureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color iconColor,
    required String buttonText,
    required Color buttonColor,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(
                buttonText,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyAdventure(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFCC80),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.flag, color: Color(0xFFE65100), size: 16),
                  ),
                  const SizedBox(width: 8),
                  const Text('Misi Belajar Hari Ini', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
              const Text('Harian', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 14),
          _buildDailyTaskItem(
            icon: Icons.hearing,
            iconBg: const Color(0xFFB9F6CA),
            iconColor: const Color(0xFF00C853),
            title: 'Dengar Suara Huruf',
            subtitle: appState.stars > 0 ? 'Misi Selesai (+5 ⭐)' : 'Buka Latihan untuk dengar suara',
            subtitleColor: appState.stars > 0 ? const Color(0xFF00C853) : Colors.grey,
            trailing: IconButton(
              icon: Icon(
                appState.stars > 0 ? Icons.check_circle : Icons.play_circle_outline,
                color: appState.stars > 0 ? const Color(0xFF00C853) : const Color(0xFFFF8C00),
                size: 26,
              ),
              onPressed: () {
                appState.setWritingTrack(false);
                MainNavigation.switchTab(context, 2);
              },
            ),
          ),
          const Divider(height: 20),
          _buildDailyTaskItem(
            icon: Icons.edit,
            iconBg: const Color(0xFFE3F2FD),
            iconColor: const Color(0xFF1565C0),
            title: 'Latihan Tulis Huruf',
            subtitle: '${appState.completedLetters} huruf terselesaikan',
            trailing: InkWell(
              onTap: () {
                appState.setWritingTrack(true);
                MainNavigation.switchTab(context, 2);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text('Tulis', style: TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          ),
          const Divider(height: 20),
          InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: const Row(
                    children: [
                      Icon(Icons.card_giftcard, color: Colors.orange),
                      SizedBox(width: 8),
                      Text('Peti Hadiah Ceria'),
                    ],
                  ),
                  content: Text(
                    appState.stars >= 10
                        ? 'Hore! Kamu sudah mengumpulkan ${appState.stars} bintang! Teruslah rajin belajar membaca dan menulis! 🎁✨'
                        : 'Kumpulkan minimal 10 bintang dari latihan untuk membuka hadiah ini! Sekarang kamu punya ${appState.stars} bintang.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.card_giftcard, color: Colors.orange),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Peti Hadiah Bintang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text(
                          appState.stars >= 10 ? 'Ketuk untuk membuka hadiah! 🎉' : 'Dapatkan 10 bintang untuk membuka!',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    appState.stars >= 10 ? Icons.lock_open : Icons.lock_outline,
                    color: appState.stars >= 10 ? Colors.green : Colors.grey,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyTaskItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    Color? subtitleColor,
    required Widget trailing,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text(
                subtitle,
                style: TextStyle(
                  color: subtitleColor ?? Colors.grey,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        trailing,
      ],
    );
  }
}
