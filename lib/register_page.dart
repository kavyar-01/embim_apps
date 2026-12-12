import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'landing_page.dart' show EmbimBottomNavBar;
import 'responsive.dart';
import 'services/auth_service.dart';
import 'widgets/status_view.dart';

const primaryColor = Color(0xFF155DFC);
const backgroundColor = Color(0xFFF7F9FB);
const borderColor = Color(0xFFE5E7EB);
const textColor = Color(0xFF182234);
const mutedColor = Color(0xFF6A7282);

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.onLogin});

  final VoidCallback? onLogin;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocusNode = FocusNode();

  bool _hidePassword = true;
  bool _memuat = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // CREATE (external): menyimpan akun baru ke tabel MySQL `pengguna`.
  // Kata sandi di-hash oleh server sebelum disimpan.
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      if (_passwordValidationError(_password.text) != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _passwordFocusNode.requestFocus();
        });
      }
      return;
    }

    // Nomor disimpan tanpa angka 0 di depan, contoh 081234 -> 81234.
    final localPhone = _phone.text.replaceFirst(RegExp(r'^0+'), '');

    setState(() => _memuat = true);
    try {
      await AuthService.instance.register(
        nama: _name.text.trim(),
        email: _email.text.trim(),
        noTelepon: localPhone,
        kataSandi: _password.text,
      );
      if (!mounted) return;
      tampilkanPesan(context, 'Akun berhasil dibuat. Silakan masuk.');
      if (widget.onLogin != null) {
        widget.onLogin!();
      } else {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      if (mounted) tampilkanPesan(context, e.toString(), gagal: true);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  void _togglePasswordVisibility() {
    final wasFocused = _passwordFocusNode.hasFocus;
    final selection = _password.selection;
    setState(() => _hidePassword = !_hidePassword);

    if (!wasFocused) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _passwordFocusNode.requestFocus();
      _password.selection = selection;
    });
  }

  String? _passwordValidationError(String? value) {
    final password = value ?? '';
    if (password.length < 10 ||
        !RegExp(r'[a-z]').hasMatch(password) ||
        !RegExp(r'[A-Z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password)) {
      return 'Kata sandi belum memenuhi ketentuan.';
    }
    return null;
  }

  InputDecoration _inputDecoration(
    String hint, {
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: mutedColor, fontSize: 13),
      filled: true,
      fillColor: backgroundColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      enabledBorder: outline(borderColor),
      focusedBorder: outline(primaryColor),
      errorBorder: outline(Colors.red),
      focusedErrorBorder: outline(Colors.red),
    );
  }

  Widget _field(String label, Widget input) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          input,
        ],
      ),
    );
  }

  Widget _passwordRule(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        label,
        style: const TextStyle(color: mutedColor, fontSize: 12, height: 1.4),
      ),
    );
  }

  Widget _policyLink(String label) {
    return InkWell(
      onTap: () => _message('$label belum terhubung.'),
      child: Text(
        label,
        style: const TextStyle(color: primaryColor, fontSize: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
          child: KontenTengah(
            maxWidth: 480,
            child: Column(
              children: [
                const Text(
                  'EMBIM',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0D000000),
                        offset: Offset(0, 2),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Buat Akun Baru',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 28),
                          _field(
                            'Nama Lengkap',
                            TextFormField(
                              controller: _name,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              decoration: _inputDecoration(
                                'Masukkan nama lengkap',
                              ),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Nama lengkap wajib diisi.'
                                  : null,
                            ),
                          ),
                          _field(
                            'Alamat Email',
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              decoration: _inputDecoration('contoh@email.com'),
                              validator: (value) {
                                final email = value?.trim() ?? '';
                                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(email)) {
                                  return 'Masukkan email yang valid.';
                                }
                                return null;
                              },
                            ),
                          ),
                          _field(
                            'Nomor Telepon',
                            TextFormField(
                              controller: _phone,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: _inputDecoration(
                                '8123456789',
                                prefixIcon: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 17,
                                  ),
                                  child: Text('+62'),
                                ),
                              ),
                              validator: (value) {
                                final phone = (value ?? '').replaceFirst(
                                  RegExp(r'^0+'),
                                  '',
                                );
                                if (!RegExp(r'^8\d{8,11}$').hasMatch(phone)) {
                                  return 'Masukkan nomor seluler Indonesia '
                                      'tanpa +62.';
                                }
                                return null;
                              },
                            ),
                          ),
                          _field(
                            'Kata Sandi',
                            TextFormField(
                              controller: _password,
                              focusNode: _passwordFocusNode,
                              obscureText: _hidePassword,
                              autocorrect: false,
                              enableSuggestions: false,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.newPassword],
                              onFieldSubmitted: (_) => _register(),
                              decoration: _inputDecoration(
                                'Buat kata sandi yang kuat',
                                suffixIcon: Focus(
                                  canRequestFocus: false,
                                  descendantsAreFocusable: false,
                                  child: IconButton(
                                    tooltip: _hidePassword
                                        ? 'Tampilkan kata sandi'
                                        : 'Sembunyikan kata sandi',
                                    onPressed: _togglePasswordVisibility,
                                    icon: Icon(
                                      _hidePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: mutedColor,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                              validator: _passwordValidationError,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: backgroundColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Kata sandi harus memuat:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                _passwordRule('Minimal 10 karakter'),
                                _passwordRule('Minimal satu huruf kecil'),
                                _passwordRule('Minimal satu huruf kapital'),
                                _passwordRule('Minimal satu angka'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 3,
                            runSpacing: 3,
                            children: [
                              const Text(
                                'Dengan mendaftar, saya menyetujui',
                                style: TextStyle(fontSize: 12),
                              ),
                              _policyLink('Syarat & Ketentuan,'),
                              _policyLink('Kebijakan Privasi,'),
                              const Text('dan', style: TextStyle(fontSize: 12)),
                              _policyLink('Kebijakan Penggunaan EMBIM.'),
                            ],
                          ),
                          const SizedBox(height: 28),
                          ElevatedButton(
                            onPressed: _memuat ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(50),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _memuat
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Buat Akun',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 22),
                          const Divider(color: backgroundColor),
                          const SizedBox(height: 12),
                          const Text(
                            'SUDAH PUNYA AKUN?',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: mutedColor,
                              fontSize: 12,
                              letterSpacing: 1.1,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (widget.onLogin != null) {
                                widget.onLogin!();
                              } else {
                                Navigator.of(context)
                                    .pushReplacementNamed('/login');
                              }
                            },
                            child: const Text(
                              'Masuk di sini',
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                color: Color.fromRGBO(21, 93, 252, 1),
                                decorationColor: Color.fromRGBO(21, 93, 252, 1),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  '© 2026 EMBIM. Hak cipta dilindungi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedColor, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const EmbimBottomNavBar(activeIndex: 3),
    );
  }
}
