
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_client.dart';
import '../../core/auth_store.dart';
import '../../shared/snack.dart';

class SettingPage extends StatefulWidget {
  final ApiClient api;
  final AuthStore auth;

  const SettingPage({
    super.key,
    required this.api,
    required this.auth,
  });

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  static const Color primary = Color(0xFFC484F5);
  static const Color primaryDark = Color(0xFFA855E8);
  static const Color accent = Color(0xFF7C3AED);
  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color bgSoft = Color(0xFFFAFAFC);
  static const Color borderColor = Color(0xFFEDE9F6);

  final _kost = TextEditingController();
  final _bankName = TextEditingController();
  final _bankAccount = TextEditingController();
  final _bankHolder = TextEditingController();

  int _dueDay = 5;
  bool _loading = true;
  bool _saving = false;
  bool _loggingOut = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ================= LOAD SETTINGS =================

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await widget.api.dio.get('/api/owner/settings');
      final d = res.data['data'] as Map<String, dynamic>;

      _kost.text = d['kost_name'] ?? '';
      _bankName.text = d['bank_name'] ?? '';
      _bankAccount.text = d['bank_account'] ?? '';
      _bankHolder.text = d['bank_holder'] ?? '';
      _dueDay = int.parse('${d['due_day']}');
    } catch (e) {
      _error = errorMessage(e);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // ================= SAVE SETTINGS =================

  Future<void> _save() async {
    if (_kost.text.trim().isEmpty) {
      setState(() => _error = 'Nama kost wajib diisi');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.api.dio.put(
        '/api/owner/settings',
        data: {
          'kost_name': _kost.text.trim(),
          'due_day': _dueDay,
          'bank_name': _bankName.text.trim(),
          'bank_account': _bankAccount.text.trim(),
          'bank_holder': _bankHolder.text.trim(),
        },
      );

      if (mounted) {
        showSnack(context, 'Pengaturan berhasil disimpan');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = errorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // ================= CHANGE PASSWORD =================

  void _changePassword() {
    context.push('/change-password');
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
            'Konfirmasi Logout',
            style: TextStyle(
              color: textDark,
              fontSize: 17,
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
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: textMuted),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD20D0D),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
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
      showSnack(context, 'Gagal logout: $e');
    }
  }

  @override
  void dispose() {
    _kost.dispose();
    _bankName.dispose();
    _bankAccount.dispose();
    _bankHolder.dispose();
    super.dispose();
  }

  // ================= SECTION HEADER =================

  Widget _sectionHeader(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: primary.withOpacity(0.13),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: accent, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= INPUT FIELD =================

  Widget _inputField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(
            fontSize: 14,
            color: textDark,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFFB0A9BC),
              fontSize: 13,
            ),
            prefixIcon: Icon(
              icon,
              size: 19,
              color: primaryDark,
            ),
            filled: true,
            fillColor: bgSoft,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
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

  // ================= CARD =================

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.07),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgSoft,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Pengaturan',
          style: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: textDark),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: borderColor),
        ),
      ),

      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: primaryDark,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // HEADER
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [primary, primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Kelola Pengaturan Kost',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                'Atur informasi kost dan rekening pembayaran dalam satu tempat.',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.settings_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // INFORMASI KOST
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeader(
                          Icons.apartment_rounded,
                          'Informasi Kost',
                          'Identitas dan pengaturan tagihan kost',
                        ),
                        const SizedBox(height: 22),

                        _inputField(
                          label: 'Nama Kost',
                          hint: 'Masukkan nama kost',
                          icon: Icons.home_work_outlined,
                          controller: _kost,
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'Tanggal Jatuh Tempo',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textDark,
                          ),
                        ),

                        const SizedBox(height: 8),

                        DropdownButtonFormField<int>(
                          value: _dueDay,
                          isExpanded: true,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.calendar_month_rounded,
                              color: primaryDark,
                              size: 19,
                            ),
                            filled: true,
                            fillColor: bgSoft,
                            contentPadding:
                                const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: borderColor,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: borderColor,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: primaryDark,
                                width: 1.5,
                              ),
                            ),
                          ),
                          items: [
                            for (var d = 1; d <= 28; d++)
                              DropdownMenuItem(
                                value: d,
                                child: Text(
                                  'Tanggal $d setiap bulan',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: textDark,
                                  ),
                                ),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _dueDay = v);
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // REKENING PEMBAYARAN
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeader(
                          Icons.account_balance_rounded,
                          'Rekening Pembayaran',
                          'Informasi rekening tujuan transfer penyewa',
                        ),
                        const SizedBox(height: 22),

                        _inputField(
                          label: 'Nama Bank',
                          hint: 'Contoh: BCA, BRI, Mandiri',
                          icon: Icons.account_balance_outlined,
                          controller: _bankName,
                        ),

                        const SizedBox(height: 18),

                        _inputField(
                          label: 'Nomor Rekening',
                          hint: 'Masukkan nomor rekening',
                          icon: Icons.credit_card_rounded,
                          controller: _bankAccount,
                          keyboardType: TextInputType.number,
                        ),

                        const SizedBox(height: 18),

                        _inputField(
                          label: 'Atas Nama',
                          hint: 'Nama pemilik rekening',
                          icon: Icons.person_outline_rounded,
                          controller: _bankHolder,
                        ),

                        const SizedBox(height: 14),

                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F0FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: accent,
                                size: 18,
                              ),
                              SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  'Pastikan informasi rekening benar agar penyewa dapat melakukan transfer ke rekening yang sesuai.',
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 11,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ERROR
                  if (_error != null) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFFFDADA),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFD20D0D),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                color: Color(0xFFD20D0D),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // BUTTON SIMPAN
                  SizedBox(
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryDark,
                        disabledBackgroundColor: primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      icon: _saving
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
                        _saving
                            ? 'Menyimpan...'
                            : 'Simpan Pengaturan',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // BUTTON GANTI PASSWORD
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _changePassword,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryDark,
                        side: const BorderSide(
                          color: primaryDark,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      icon: const Icon(
                        Icons.lock_reset_rounded,
                        size: 20,
                      ),
                      label: const Text(
                        'Ganti Password',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // BUTTON LOGOUT
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _loggingOut ? null : _logout,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFD20D0D),
                        side: const BorderSide(
                          color: Color(0xFFFFDADA),
                        ),
                        backgroundColor: const Color(0xFFFFF7F7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      icon: _loggingOut
                          ? const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                color: Color(0xFFD20D0D),
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.logout_rounded,
                              size: 20,
                            ),
                      label: Text(
                        _loggingOut ? 'Keluar...' : 'Logout',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}
