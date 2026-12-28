import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../main_navigation.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();
  String _selectedAge = '5-6 Tahun';
  bool _focusLatin = true;
  bool _focusIqro = true;
  bool _agreeTerms = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _goToHome(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainNavigation()),
      (Route<dynamic> route) => false,
    );
  }

  Future<void> _registerWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final user = await authService.signInWithGoogle();
      _goToHome('Akun Google ${user.email ?? ''} berhasil terdaftar & masuk! 🎉');
    } on AuthException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _register() async {
    final email = _emailCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    final password = _passwordCtrl.text;
    final confirmPassword = _confirmPasswordCtrl.text;

    if (email.isEmpty) {
      _showError('Harap masukkan alamat Gmail keluarga / orang tua.');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _showError('Format email tidak valid (contoh: ayah.budi@gmail.com).');
      return;
    }

    if (password.length < 6) {
      _showError('Kata sandi minimal 6 karakter.');
      return;
    }

    if (password != confirmPassword) {
      _showError('Konfirmasi kata sandi tidak cocok.');
      return;
    }

    if (!_agreeTerms) {
      _showError('Harap setujui Syarat & Ketentuan ramah anak.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await authService.registerWithEmail(
        email: email,
        password: password,
        name: name.isNotEmpty ? name : 'Petualang Cilik',
        ageGroup: _selectedAge,
        focusLatin: _focusLatin,
        focusIqro: _focusIqro,
      );
      _goToHome('Akun $email berhasil didaftarkan! Selamat belajar 🎉');
    } on AuthException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE3F2FD),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3142)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Daftar Akun Baru',
          style: TextStyle(
            color: Color(0xFF2D3142),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeaderDecoration(),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _registerWithGoogle,
                        icon: const Icon(Icons.g_mobiledata, color: Colors.blue, size: 30),
                        label: const Text(
                          'Daftar Cepat dengan Google',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: Colors.grey.shade300),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'atau isi formulir profil anak',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildRegistrationForm(),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Sudah punya akun Ubaca? ', style: TextStyle(color: Colors.grey)),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE0B2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Masuk di Sini →',
                              style: TextStyle(
                                color: Color(0xFFD84315),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildSecurityBadge(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderDecoration() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFE3F2FD),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      padding: const EdgeInsets.only(top: 10, bottom: 30),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, color: Colors.orange, size: 16),
                SizedBox(width: 4),
                Text(
                  'Mulai Petualangan Literasi!',
                  style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFFFCC80), width: 3),
                ),
                child: const Icon(Icons.face, size: 55, color: Color(0xFF8D6E63)),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Color(0xFF00C853), shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 14),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Buat Akun Baru Ubaca 🎉',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2D3142)),
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Belajar membaca fonik latin & iqro interaktif seru tanpa ribet kata sandi!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegistrationForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInputLabel(Icons.email, 'Alamat Gmail Orang Tua / Keluarga'),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: 'contoh: ayah.budi@gmail.com',
              filled: true,
              fillColor: const Color(0xFFF5F7FA),
              prefixIcon: const Icon(Icons.mail_outline, color: Colors.grey),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 18),

          _buildInputLabel(Icons.child_care, 'Nama Panggilan Si Kecil', iconColor: Colors.green),
          TextField(
            controller: _nameCtrl,
            enabled: !_isLoading,
            decoration: InputDecoration(
              hintText: 'Misal: Budi, Rayyan, atau Kayla',
              filled: true,
              fillColor: const Color(0xFFF5F7FA),
              prefixIcon: const Icon(Icons.face, color: Colors.grey),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 18),

          _buildInputLabel(Icons.lock, 'Kata Sandi (min. 6 karakter)', iconColor: Colors.deepOrange),
          TextField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            enabled: !_isLoading,
            decoration: InputDecoration(
              hintText: 'Buat kata sandi akun',
              filled: true,
              fillColor: const Color(0xFFF5F7FA),
              prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 14),

          _buildInputLabel(Icons.lock_reset, 'Konfirmasi Kata Sandi', iconColor: Colors.deepOrange),
          TextField(
            controller: _confirmPasswordCtrl,
            obscureText: _obscureConfirm,
            enabled: !_isLoading,
            decoration: InputDecoration(
              hintText: 'Ulangi kata sandi',
              filled: true,
              fillColor: const Color(0xFFF5F7FA),
              prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInputLabel(Icons.cake, 'Usia Anak', iconColor: Colors.orange),
              const Text('Pilih satu', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 6),
          _buildAgeOption('3-4 Tahun', 'Pemula Fonik', Icons.toys),
          const SizedBox(height: 6),
          _buildAgeOption('5-6 Tahun', 'TK / PAUD', Icons.school),
          const SizedBox(height: 6),
          _buildAgeOption('7+ Tahun', 'SD / Lancar', Icons.menu_book),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInputLabel(Icons.track_changes, 'Fokus Belajar Pertama', iconColor: Colors.blue),
              const Text('Bisa pilih keduanya', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 6),
          _buildFocusOption(
            'Membaca Fonik Latin',
            'Kenal alfabet, suku kata, & gambar riang',
            Icons.abc,
            _focusLatin,
            (val) => setState(() => _focusLatin = val),
            const Color(0xFFBBDEFB),
          ),
          const SizedBox(height: 8),
          _buildFocusOption(
            'Iqro & Hijaiyah Ceria',
            'Makhraj huruf & harakat Iqro 1-6',
            Icons.menu_book_rounded,
            _focusIqro,
            (val) => setState(() => _focusIqro = val),
            const Color(0xFFB9F6CA),
          ),
          const SizedBox(height: 20),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _agreeTerms,
                  onChanged: (val) => setState(() => _agreeTerms = val ?? false),
                  activeColor: const Color(0xFFFF8C00),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Saya menyetujui Kebijakan Ramah Anak Ubaca (100% Aman & Tanpa Iklan).',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _register,
              icon: _isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text(
                      'Buat Akun & Mulai Belajar!',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
              label: _isLoading
                  ? const SizedBox.shrink()
                  : const Icon(Icons.rocket_launch, color: Colors.white),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8C00),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 3,
                shadowColor: const Color(0xFFFF8C00).withValues(alpha: 0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputLabel(IconData icon, String text, {Color iconColor = const Color(0xFF1565C0)}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF2D3142)),
          ),
        ],
      ),
    );
  }

  Widget _buildAgeOption(String title, String subtitle, IconData icon) {
    bool isSelected = _selectedAge == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedAge = title),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF3E0) : const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF8C00) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFFFF8C00) : Colors.grey, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? const Color(0xFFE65100) : Colors.black87,
                ),
              ),
            ),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildFocusOption(
    String title,
    String desc,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
    Color activeColor,
  ) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: value ? activeColor.withValues(alpha: 0.25) : const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: value ? Colors.blue.shade700 : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: value ? Colors.blue.shade800 : Colors.grey, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(desc, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                ],
              ),
            ),
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: Colors.blue.shade700,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_user, color: Color(0xFF0277BD), size: 16),
          SizedBox(width: 8),
          Text(
            '100% Aman & Ramah Anak • Tanpa Iklan Bebas',
            style: TextStyle(color: Color(0xFF0277BD), fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
