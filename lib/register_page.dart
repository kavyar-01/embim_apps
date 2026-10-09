import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const EmbimApp());
}

const primaryColor = Color(0xFF155DFC);
const backgroundColor = Color(0xFFF7F9FB);
const borderColor = Color(0xFFE5E7EB);
const textColor = Color(0xFF182234);
const mutedColor = Color(0xFF99A1AF);

class EmbimApp extends StatelessWidget {
  const EmbimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EMBIM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: textColor, fontSize: 13),
        ),
      ),
      home: const RegisterPage(),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({
    super.key,
    this.onLogin,
    this.onDestinationSelected,
  });

  final VoidCallback? onLogin;
  final ValueChanged<int>? onDestinationSelected;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  bool _hidePassword = true;

  bool get _hasLength => _password.text.length >= 10;
  bool get _hasLowercase => RegExp(r'[a-z]').hasMatch(_password.text);
  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(_password.text);
  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(_password.text);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void _register() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    // Nomor lokal dikonversi menjadi format internasional.
    final localPhone = _phone.text.replaceFirst(RegExp(r'^0+'), '');
    final internationalPhone = '+62$localPhone';

    // Hubungkan ke API pendaftaran menggunakan:
    // _name.text.trim(), _email.text.trim(),
    // internationalPhone, dan _password.text.
    // Jangan mencetak password atau data pribadi ke log.

    _message(
      internationalPhone.isNotEmpty
          ? 'Form valid. Layanan pendaftaran belum terhubung.'
          : 'Nomor telepon tidak valid.',
    );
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
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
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
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          input,
        ],
      ),
    );
  }

  Widget _passwordRule(String label, bool passed) {
    final color = passed ? const Color(0xFF16A34A) : mutedColor;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check : Icons.circle,
            size: passed ? 13 : 5,
            color: color,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: color, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _policyLink(String label) {
    return InkWell(
      onTap: () => _message('$label belum terhubung.'),
      child: Text(
        label,
        style: const TextStyle(color: primaryColor, fontSize: 11),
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
                          'Create New Account!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 28),
                        _field(
                          'Full Name',
                          TextFormField(
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            decoration: _inputDecoration(
                              'Enter your full name',
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Nama lengkap wajib diisi.'
                                    : null,
                          ),
                        ),
                        _field(
                          'Email Address',
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            decoration: _inputDecoration('example@email.com'),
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
                          'Phone Number',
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
                              final phone = (value ?? '')
                                  .replaceFirst(RegExp(r'^0+'), '');
                              if (!RegExp(r'^8\d{8,11}$').hasMatch(phone)) {
                                return 'Masukkan nomor seluler Indonesia '
                                    'tanpa +62.';
                              }
                              return null;
                            },
                          ),
                        ),
                        _field(
                          'Password',
                          TextFormField(
                            controller: _password,
                            obscureText: _hidePassword,
                            autocorrect: false,
                            enableSuggestions: false,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.newPassword],
                            onChanged: (_) => setState(() {}),
                            onFieldSubmitted: (_) => _register(),
                            decoration: _inputDecoration(
                              'Create a strong password',
                              suffixIcon: IconButton(
                                tooltip: _hidePassword
                                    ? 'Tampilkan password'
                                    : 'Sembunyikan password',
                                onPressed: () => setState(
                                  () => _hidePassword = !_hidePassword,
                                ),
                                icon: Icon(
                                  _hidePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: mutedColor,
                                  size: 20,
                                ),
                              ),
                            ),
                            validator: (_) {
                              if (!_hasLength ||
                                  !_hasLowercase ||
                                  !_hasUppercase ||
                                  !_hasNumber) {
                                return 'Password belum memenuhi ketentuan.';
                              }
                              return null;
                            },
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
                                'Password must contain:',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              _passwordRule('10+ characters', _hasLength),
                              _passwordRule(
                                'At least one lowercase letter',
                                _hasLowercase,
                              ),
                              _passwordRule(
                                'At least one uppercase letter',
                                _hasUppercase,
                              ),
                              _passwordRule('At least one number', _hasNumber),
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
                              "By registering, I agree to EMBIM's",
                              style: TextStyle(fontSize: 11),
                            ),
                            _policyLink('Terms & Conditions,'),
                            _policyLink('Privacy Policy,'),
                            const Text(
                              'and',
                              style: TextStyle(fontSize: 11),
                            ),
                            _policyLink('Acceptable Use Policy.'),
                          ],
                        ),
                        const SizedBox(height: 28),
                        ElevatedButton(
                          onPressed: _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(50),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Create Account',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Divider(color: backgroundColor),
                        const SizedBox(height: 12),
                        const Text(
                          'ALREADY HAVE AN ACCOUNT?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: mutedColor,
                            fontSize: 11,
                            letterSpacing: 1.1,
                          ),
                        ),
                        TextButton(
                          onPressed: widget.onLogin ??
                              () => _message('Halaman login belum terhubung.'),
                          child: const Text(
                            'Login here',
                            style: TextStyle(
                              decoration: TextDecoration.underline,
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
                '© 2026 EMBIM. All rights reserved.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedColor, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: borderColor)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
              (states) => TextStyle(
                fontSize: 10,
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: states.contains(WidgetState.selected)
                    ? primaryColor
                    : mutedColor,
              ),
            ),
            iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
              (states) => IconThemeData(
                size: 20,
                color: states.contains(WidgetState.selected)
                    ? primaryColor
                    : mutedColor,
              ),
            ),
          ),
          child: NavigationBar(
            height: 68,
            selectedIndex: 3,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            indicatorColor: const Color(0xFFEFF6FF),
            onDestinationSelected: widget.onDestinationSelected ??
                (_) => _message('Navigasi halaman belum terhubung.'),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.event_available_outlined),
                label: 'My Booking',
              ),
              NavigationDestination(
                icon: Icon(Icons.build_outlined),
                label: 'Maintenance',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                label: 'Account',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
