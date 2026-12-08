import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/sample_lab_data.dart';
import '../services/lab_storage_service.dart';
import '../theme/sipelab_theme.dart';
import '../widgets/sipelab_login_illustration.dart';

enum LoginRole {
  admin('Admin Laboratorium (Web)'),
  user('Pengguna / Peminjam (Android)');

  final String label;
  const LoginRole(this.label);
}

class LoginScreen extends StatefulWidget {
  final void Function(String activeUserLabel) onLoginAdmin;
  final void Function(String borrowerName) onLoginUser;

  const LoginScreen({
    super.key,
    required this.onLoginAdmin,
    required this.onLoginUser,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late LoginRole _selectedRole = kIsWeb ? LoginRole.admin : LoginRole.user;

  // Controller untuk Admin
  final TextEditingController _adminUserController =
      TextEditingController(text: 'admin');
  final TextEditingController _adminPassController = TextEditingController();
  bool _obscurePassword = true;

  // Controller untuk Pengguna
  final TextEditingController _borrowerNameController = TextEditingController();

  // Kredensial demo sederhana untuk tahap pengembangan lokal
  static const String _demoAdminUser = 'admin';
  static const String _demoAdminPass = 'sipelab123';

  @override
  void dispose() {
    _adminUserController.dispose();
    _adminPassController.dispose();
    _borrowerNameController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_selectedRole == LoginRole.admin) {
      final username = _adminUserController.text.trim();
      final password = _adminPassController.text.trim();

      if (username == _demoAdminUser && password == _demoAdminPass) {
        widget.onLoginAdmin(username);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Login Admin gagal. Gunakan Username dan Password Dengan Benar !!!',
            ),
          ),
        );
      }
    } else {
      final borrower = _borrowerNameController.text.trim();
      if (borrower.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Masukkan nama atau identitas peminjam terlebih dahulu.'),
          ),
        );
        return;
      }
      widget.onLoginUser(borrower);
    }
  }

  Future<void> _confirmResetData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Data Awal'),
        content: const Text(
          'Semua perubahan katalog dan riwayat peminjaman akan dihapus dan dikembalikan ke data awal. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    restoreDefaultData();
    await LabStorageService.clearAll();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data berhasil dikembalikan ke kondisi awal.'),
      ),
    );
  }

  Widget _buildLoginCard() {
    final isAdmin = _selectedRole == LoginRole.admin;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Masuk ke Akun',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: SipelabPalette.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _selectedRole.label,
              style: const TextStyle(
                fontSize: 12.5,
                color: SipelabPalette.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<LoginRole>(
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: SipelabPalette.primaryBlue,
                selectedForegroundColor: Colors.white,
                foregroundColor: SipelabPalette.primaryNavy,
                side: const BorderSide(color: SipelabPalette.borderBlue),
              ),
              segments: const [
                ButtonSegment(
                  value: LoginRole.admin,
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  label: Text('Admin'),
                ),
                ButtonSegment(
                  value: LoginRole.user,
                  icon: Icon(Icons.person_outline),
                  label: Text('Pengguna'),
                ),
              ],
              selected: {_selectedRole},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedRole = selection.first;
                });
              },
            ),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isAdmin
                  ? Column(
                      key: const ValueKey('admin-form'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _adminUserController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Username Admin',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _adminPassController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _handleSubmit(),
                          decoration: InputDecoration(
                            labelText: 'Password Admin',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? 'Tampilkan password'
                                  : 'Sembunyikan password',
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '',
                          style: TextStyle(
                            fontSize: 12,
                            color: SipelabPalette.textMuted,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      key: const ValueKey('user-form'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _borrowerNameController,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _handleSubmit(),
                          decoration: const InputDecoration(
                            labelText: 'Nama Lengkap / NIM / Prodi',
                            hintText: 'Contoh: 20240801272 - Teknik Informatika',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Masuk sebagai peminjam untuk melihat katalog 4 lab & mengajukan pinjaman.',
                          style: TextStyle(
                            fontSize: 12,
                            color: SipelabPalette.textMuted,
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _handleSubmit,
              icon: const Icon(Icons.login),
              label: Text(
                isAdmin ? 'Masuk sebagai Admin' : 'Masuk sebagai Pengguna',
              ),
            ),
            const SizedBox(height: 12),
            const Divider(color: SipelabPalette.borderBlue),
            TextButton.icon(
              onPressed: _confirmResetData,
              icon: Icon(Icons.restart_alt, color: Colors.red.shade700),
              label: Text(
                'Reset Data Awal',
                style: TextStyle(color: Colors.red.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SIPELAB — Masuk'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 760;

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          flex: 5,
                          child: SipelabLoginIllustration(height: 370),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 5,
                          child: _buildLoginCard(),
                        ),
                      ],
                    );
                  }

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SipelabLoginIllustration(height: 170),
                      const SizedBox(height: 16),
                      _buildLoginCard(),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}