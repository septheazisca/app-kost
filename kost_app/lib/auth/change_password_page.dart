
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/api_client.dart';
import '../core/auth_store.dart';

class ChangePasswordPage extends StatefulWidget {
  final AuthStore auth;
  final ApiClient api;

  const ChangePasswordPage({
    super.key,
    required this.auth,
    required this.api,
  });

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  // PALET WARNA
  static const Color primary = Color(0xFFC484F5);
  static const Color primaryDark = Color(0xFFA855E8);
  static const Color primaryLight = Color(0xFFE9D0FC);
  static const Color primaryXlight = Color(0xFFF8F0FF);
  static const Color accent = Color(0xFF7C3AED);

  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color bgSoft = Color(0xFFFAFAFC);
  static const Color borderColor = Color(0xFFEDE9F6);

  static const Color danger = Color(0xFFD20D0D);
  static const Color success = Color(0xFF00C14A);

  // CONTROLLER
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  // STATE
  bool _loading = false;
  bool _loggingOut = false;

  bool _showOld = false;
  bool _showNew = false;
  bool _showConfirm = false;

  String? _error;

  // ================= SUBMIT PASSWORD =================

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (_old.text.isEmpty ||
        _new.text.isEmpty ||
        _confirm.text.isEmpty) {
      setState(() => _error = 'Semua kolom wajib diisi');
      return;
    }

    if (_new.text.length < 6) {
      setState(() => _error = 'Password baru minimal 6 karakter');
      return;
    }

    if (_new.text != _confirm.text) {
      setState(() => _error = 'Konfirmasi password tidak sama');
      return;
    }

    if (_old.text == _new.text) {
      setState(() => _error =
          'Password baru harus berbeda dari password lama');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await widget.api.dio.post(
        '/api/auth/change-password',
        data: {
          'old_password': _old.text,
          'new_password': _new.text,
        },
      );

      await widget.auth.setMustChange(false);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Password berhasil diperbarui',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor: success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

      context.go(
        widget.auth.role == 'owner' ? '/owner' : '/tenant',
      );
    } catch (e) {
      if (mounted) {
        setState(() => _error = errorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // ================= LOGOUT =================

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Konfirmasi Keluar',
            style: TextStyle(
              color: textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun?',
            style: TextStyle(
              color: textMuted,
              fontSize: 13,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: textMuted),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    setState(() => _loggingOut = true);

    try {
      await widget.auth.clear();

      if (!mounted) return;

      context.go('/login');
    } catch (e) {
      if (!mounted) return;

      setState(() => _loggingOut = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal keluar: $e'),
          backgroundColor: danger,
        ),
      );
    }
  }

  // ================= PASSWORD FIELD =================

  Widget _passwordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool visible,
    required VoidCallback toggleVisibility,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: textDark,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 9),

        TextField(
          controller: controller,
          obscureText: !visible,
          onChanged: (_) {
            if (_error != null) {
              setState(() => _error = null);
            }
          },
          style: const TextStyle(
            color: textDark,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFFB0A9BC),
              fontSize: 13,
            ),
            prefixIcon: Icon(
              icon,
              color: primaryDark,
              size: 20,
            ),
            suffixIcon: IconButton(
              tooltip: visible
                  ? 'Sembunyikan password'
                  : 'Tampilkan password',
              onPressed: toggleVisibility,
              icon: Icon(
                visible
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                color: textMuted,
                size: 20,
              ),
            ),
            filled: true,
            fillColor: bgSoft,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: borderColor,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: borderColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: primaryDark,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    final mustChange = widget.auth.mustChangePassword;

    return Scaffold(
      backgroundColor: bgSoft,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Ganti Password',
          style: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(
          color: textDark,
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: _loggingOut ? null : _logout,
            icon: const Icon(
              Icons.logout_rounded,
              color: danger,
            ),
          ),
          const SizedBox(width: 6),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: borderColor,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // HEADER
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      primary,
                      primaryDark,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Keamanan Akun',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Perbarui password secara berkala untuk menjaga keamanan akun kamu.',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // NOTIFICATION
              if (mustChange) ...[
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7E8),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFFFE1AE),
                    ),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFFFF9829),
                        size: 21,
                      ),
                      SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          'Demi keamanan, silakan ganti password awal kamu sebelum melanjutkan.',
                          style: TextStyle(
                            color: Color(0xFF9A5B08),
                            fontSize: 12,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // FORM CARD
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: borderColor,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.07),
                      blurRadius: 18,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [
                        Container(
                          width: 43,
                          height: 43,
                          decoration: BoxDecoration(
                            color: primaryXlight,
                            borderRadius:
                                BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.password_rounded,
                            color: accent,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ubah Password',
                                style: TextStyle(
                                  color: textDark,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Masukkan password akun kamu',
                                style: TextStyle(
                                  color: textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // PASSWORD LAMA
                    _passwordField(
                      label: 'Password Lama',
                      hint: 'Masukkan password lama',
                      controller: _old,
                      visible: _showOld,
                      toggleVisibility: () {
                        setState(() => _showOld = !_showOld);
                      },
                      icon: Icons.lock_outline_rounded,
                    ),

                    const SizedBox(height: 20),

                    // PASSWORD BARU
                    _passwordField(
                      label: 'Password Baru',
                      hint: 'Minimal 6 karakter',
                      controller: _new,
                      visible: _showNew,
                      toggleVisibility: () {
                        setState(() => _showNew = !_showNew);
                      },
                      icon: Icons.lock_reset_rounded,
                    ),

                    const SizedBox(height: 10),

                    // PASSWORD REQUIREMENT
                    Row(
                      children: [
                        Icon(
                          _new.text.length >= 6
                              ? Icons.check_circle_rounded
                              : Icons.info_outline_rounded,
                          size: 15,
                          color: _new.text.length >= 6
                              ? success
                              : textMuted,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'Password minimal 6 karakter',
                          style: TextStyle(
                            color: _new.text.length >= 6
                                ? success
                                : textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // KONFIRMASI PASSWORD
                    _passwordField(
                      label: 'Konfirmasi Password Baru',
                      hint: 'Ulangi password baru',
                      controller: _confirm,
                      visible: _showConfirm,
                      toggleVisibility: () {
                        setState(
                          () => _showConfirm = !_showConfirm,
                        );
                      },
                      icon: Icons.verified_user_outlined,
                    ),

                    // ERROR MESSAGE
                    if (_error != null) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1F1),
                          borderRadius:
                              BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFFDADA),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: danger,
                              size: 20,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  color: danger,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 26),

                    // BUTTON SIMPAN
                    SizedBox(
                      height: 52,
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _loading ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryDark,
                          disabledBackgroundColor: primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(13),
                          ),
                        ),
                        icon: _loading
                            ? const SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.save_rounded,
                                size: 19,
                              ),
                        label: Text(
                          _loading
                              ? 'Menyimpan...'
                              : 'Simpan Password',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // LOGOUT BUTTON
              SizedBox(
                height: 50,
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _loggingOut ? null : _logout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: danger,
                    backgroundColor: const Color(0xFFFFF7F7),
                    side: const BorderSide(
                      color: Color(0xFFFFDADA),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  icon: const Icon(
                    Icons.logout_rounded,
                    size: 19,
                  ),
                  label: const Text(
                    'Keluar dari Akun',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // FOOTER
              const Center(
                child: Text(
                  'Kost Manager • Keamanan Akun',
                  style: TextStyle(
                    color: textMuted,
                    fontSize: 11,
                  ),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
